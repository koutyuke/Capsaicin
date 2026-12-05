#include "boot.h"
#include "request.h"
#include <dispatch/dispatch.h>
#include <os/log.h>
#include <signal.h>
#include <stdlib.h>
#include <sysexits.h>
#include <time.h>
#include <unistd.h>

static const int64_t helper_revision = 2;
static const uint64_t idle_interval = 30 * NSEC_PER_SEC;

static void defer_sigterm(int signo) { (void)signo; }

int main(int argc, char *argv[]) {
    (void)argv;
    if (argc != 1 || geteuid() != 0)
        return EX_USAGE;
    __block struct helper_boot boot;
    __block struct helper_state state = {0};
    dispatch_queue_t queue = dispatch_get_main_queue();
    xpc_connection_t listener =
        xpc_connection_create_mach_service(HELPER_SERVICE_NAME, queue, XPC_CONNECTION_MACH_SERVICE_LISTENER);
    if (!listener)
        return EX_OSERR;
    // listener と個々の接続の両方で、要求を読む前に署名を照合する。
    if (xpc_connection_set_peer_team_identity_requirement(listener, HELPER_APP_IDENTIFIER) != 0)
        return EX_NOPERM;
    __block uint64_t last_request = 0;
    __block uint64_t recovery_grace_until = 0;
    xpc_connection_set_event_handler(listener, ^(xpc_object_t event) {
      if (xpc_get_type(event) != XPC_TYPE_CONNECTION)
          return;
      xpc_connection_t peer = (xpc_connection_t)event;
      if (xpc_connection_set_peer_team_identity_requirement(peer, HELPER_APP_IDENTIFIER) != 0) {
          xpc_connection_cancel(peer);
          return;
      }
      // pmset の終了待ちも同じキューで行い、期限切れの要求が後の要求を追い越さないようにする。
      xpc_connection_set_target_queue(peer, queue);
      __block bool requested = false;
      xpc_connection_set_event_handler(peer, ^(xpc_object_t request) {
        if (request == XPC_ERROR_CONNECTION_INVALID && requested) {
            if (!helper_remove_request(&state, &requested, &boot))
                os_log_error(OS_LOG_DEFAULT, "Helper disconnect cleanup failed");
            last_request = clock_gettime_nsec_np(CLOCK_UPTIME_RAW);
        }
        if (xpc_get_type(request) == XPC_TYPE_ERROR)
            return;
        bool success = false;
        switch (helper_request_command(request)) {
        case HELPER_COMMAND_ON:
            success = helper_add_request(&state, &requested, xpc_connection_get_euid(peer), &boot);
            if (success)
                recovery_grace_until = 0;
            break;
        case HELPER_COMMAND_OFF:
            success = helper_remove_request(&state, &requested, &boot);
            break;
        case HELPER_COMMAND_INVALID:
            break;
        }
        last_request = clock_gettime_nsec_np(CLOCK_UPTIME_RAW);
        if (xpc_get_type(request) != XPC_TYPE_DICTIONARY)
            return;
        xpc_object_t reply = xpc_dictionary_create_reply(request);
        if (!reply)
            return;
        xpc_dictionary_set_bool(reply, "success", success);
        xpc_dictionary_set_int64(reply, "revision", helper_revision);
        xpc_connection_send_message(peer, reply);
        xpc_release(reply);
      });
      xpc_connection_activate(peer);
    });
    dispatch_source_t timer = dispatch_source_create(DISPATCH_SOURCE_TYPE_TIMER, 0, 0, queue);
    dispatch_source_set_timer(timer, dispatch_time(DISPATCH_TIME_NOW, NSEC_PER_SEC), NSEC_PER_SEC, 0);
    dispatch_source_set_event_handler(timer, ^{
      if (state.request_count != 0)
          return;
      uint64_t now = clock_gettime_nsec_np(CLOCK_UPTIME_RAW);
      if (now >= recovery_grace_until && !helper_clear_owned_sleep(&state, &boot))
          os_log_error(OS_LOG_DEFAULT, "Helper idle cleanup failed");
      if (!state.owns_sleep_disabled && now - last_request >= idle_interval)
          exit(0);
    });

    dispatch_source_t termination = dispatch_source_create(DISPATCH_SOURCE_TYPE_SIGNAL, SIGTERM, 0, queue);
    if (!termination)
        return EX_OSERR;
    dispatch_source_set_event_handler(termination, ^{
      // XPC と同じキューで、処理中の要求が終わってから後片付けする。
      if (!helper_clear_owned_sleep(&state, &boot))
          os_log_error(OS_LOG_DEFAULT, "Helper SIGTERM cleanup failed");
      exit(0);
    });
    dispatch_source_set_registration_handler(termination, ^{
      // 監視を始めてから要求を受け付ける。シグナルハンドラーでは何もせず、後片付けはキューに任せる。
      if (signal(SIGTERM, defer_sigterm) == SIG_ERR)
          exit(EX_OSERR);
      // 起動の後片付けに失敗しても、署名を照合した接続からの要求は受け付ける。
      if (cleanup_boot(&boot, &state.owns_sleep_disabled) != 0)
          os_log_error(OS_LOG_DEFAULT, "Helper boot cleanup failed");
      last_request = clock_gettime_nsec_np(CLOCK_UPTIME_RAW);
      // 同じ Mac の起動内でのデーモンの再起動では、アプリが接続を張り直す時間を取る。
      if (state.owns_sleep_disabled)
          recovery_grace_until = last_request + idle_interval;
      dispatch_activate(timer);
      xpc_connection_activate(listener);
    });
    dispatch_activate(termination);
    dispatch_main();
}
