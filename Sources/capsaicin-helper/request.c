#include "request.h"
#include "boot.h"
#include <membership.h>
#include <os/log.h>
#include <string.h>

enum helper_command helper_request_command(xpc_object_t request) {
    if (xpc_get_type(request) != XPC_TYPE_DICTIONARY || xpc_dictionary_get_count(request) != 1)
        return HELPER_COMMAND_INVALID;
    xpc_object_t value = xpc_dictionary_get_value(request, "command");
    if (!value || xpc_get_type(value) != XPC_TYPE_STRING)
        return HELPER_COMMAND_INVALID;
    const char *command = xpc_string_get_string_ptr(value);
    // XPC の文字列は長さも照合し、埋め込まれた NUL の後ろを見落とさない。
    size_t length = xpc_string_get_length(value);
    if (length == 2 && memcmp(command, "on", 2) == 0)
        return HELPER_COMMAND_ON;
    if (length == 3 && memcmp(command, "off", 3) == 0)
        return HELPER_COMMAND_OFF;
    return HELPER_COMMAND_INVALID;
}

bool helper_uid_is_admin(uid_t uid) {
    uuid_t user, admin;
    int member = 0;
    return mbr_uid_to_uuid(uid, user) == 0 && mbr_gid_to_uuid(80, admin) == 0 &&
           mbr_check_membership(user, admin, &member) == 0 && member == 1;
}

bool helper_add_request(struct helper_state *state, bool *requested, uid_t uid, const struct helper_boot *boot) {
    if (!*requested && !helper_uid_is_admin(uid))
        return false;
    int reading = helper_read_sleep_disabled();
    if (reading < 0)
        return false;
    if (reading == 0) {
        // 記録してから立てる。間でデーモンが落ちても、記録を復元したデーモンが 0 を下ろし直すだけで済む。
        if (!helper_store_ownership(boot, true)) {
            os_log_error(OS_LOG_DEFAULT, "Helper could not save sleep ownership");
            return false;
        }
        state->owns_sleep_disabled = true;
        // 期限切れなどでは立ったかが分からないので所有を残し、要求がなければアイドルの確認で下ろし直す。
        if (!helper_set_sleep_disabled(true))
            return false;
    }
    if (!*requested) {
        *requested = true;
        ++state->request_count;
    }
    return true;
}

bool helper_clear_owned_sleep(struct helper_state *state, const struct helper_boot *boot) {
    if (!state->owns_sleep_disabled)
        return true;
    if (!helper_set_sleep_disabled(false))
        return false;
    state->owns_sleep_disabled = false;
    if (!helper_store_ownership(boot, false))
        os_log_error(OS_LOG_DEFAULT, "Helper could not remove sleep ownership record");
    return true;
}

bool helper_remove_request(struct helper_state *state, bool *requested, const struct helper_boot *boot) {
    if (!*requested)
        return true;
    *requested = false;
    --state->request_count;
    return state->request_count != 0 || helper_clear_owned_sleep(state, boot);
}
