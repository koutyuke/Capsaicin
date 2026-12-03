#include "request.h"
#include <errno.h>
#include <fcntl.h>
#include <signal.h>
#include <spawn.h>
#include <string.h>
#include <sys/event.h>
#include <sys/wait.h>
#include <time.h>
#include <unistd.h>

static pid_t reap_pmset(pid_t pid, int *status, int options) {
    pid_t result;
    do {
        result = waitpid(pid, status, options);
    } while (result == -1 && errno == EINTR);
    return result;
}

static bool wait_for_pmset(int queue, pid_t pid) {
    const uint64_t second = 1000000000;
    const uint64_t deadline = clock_gettime_nsec_np(CLOCK_UPTIME_RAW) + 2 * second;
    struct kevent event;
    int status;
    pid_t reaped = 0;
    EV_SET(&event, pid, EVFILT_PROC, EV_ADD | EV_ONESHOT, NOTE_EXIT, 0, NULL);
    if (kevent(queue, &event, 1, NULL, 0, NULL) == 0) {
        for (;;) {
            uint64_t now = clock_gettime_nsec_np(CLOCK_UPTIME_RAW);
            if (now >= deadline)
                break;
            uint64_t remaining = deadline - now;
            struct timespec timeout = {.tv_sec = remaining / second, .tv_nsec = remaining % second};
            int result = kevent(queue, NULL, 0, &event, 1, &timeout);
            if (result == 1 && (event.fflags & NOTE_EXIT) && !(event.flags & EV_ERROR)) {
                reaped = reap_pmset(pid, &status, 0);
                break;
            }
            if (result >= 0 || errno != EINTR)
                break;
        }
    } else if (errno == ESRCH) {
        // 登録する前に終了した子は、待ち時間を取らずに回収できる。
        reaped = reap_pmset(pid, &status, WNOHANG);
    }
    if (reaped != 0)
        return reaped == pid && WIFEXITED(status) && WEXITSTATUS(status) == 0;
    kill(pid, SIGKILL);
    reap_pmset(pid, &status, 0);
    return false;
}

static bool run_pmset(char *const arguments[], const posix_spawn_file_actions_t *actions) {
    int queue = kqueue();
    if (queue < 0)
        return false;
    char *environment[] = {NULL};
    pid_t pid;
    bool success =
        posix_spawn(&pid, arguments[0], actions, NULL, arguments, environment) == 0 && wait_for_pmset(queue, pid);
    close(queue);
    return success;
}

bool helper_set_sleep_disabled(bool disabled) {
    char *arguments[] = {"/usr/bin/pmset", "-a", "disablesleep", disabled ? "1" : "0", NULL};
    return run_pmset(arguments, NULL);
}

static int parse_sleep_disabled(char *output) {
    int result = -1;
    char *line;
    while ((line = strsep(&output, "\n")) != NULL) {
        const char *spaces = " \t\r";
        char *fields;
        char *key = strtok_r(line, spaces, &fields);
        if (!key || strcmp(key, "SleepDisabled") != 0)
            continue;
        char *value = strtok_r(NULL, spaces, &fields);
        if (result >= 0 || !value || strlen(value) != 1 || (*value != '0' && *value != '1') ||
            strtok_r(NULL, spaces, &fields))
            return -1;
        result = *value - '0';
    }
    return result;
}

int helper_read_sleep_disabled(void) {
    int output[2];
    if (pipe(output) != 0)
        return -1;
    bool success = false;
    posix_spawn_file_actions_t actions;
    if (fcntl(output[0], F_SETFL, O_NONBLOCK) == 0 && posix_spawn_file_actions_init(&actions) == 0) {
        char *arguments[] = {"/usr/bin/pmset", "-g", NULL};
        success = posix_spawn_file_actions_addclose(&actions, output[0]) == 0 &&
                  posix_spawn_file_actions_adddup2(&actions, output[1], STDOUT_FILENO) == 0 &&
                  (output[1] == STDOUT_FILENO || posix_spawn_file_actions_addclose(&actions, output[1]) == 0) &&
                  run_pmset(arguments, &actions);
        posix_spawn_file_actions_destroy(&actions);
    }
    close(output[1]);
    int result = -1;
    // 子の終了後にだけ読み、出力が上限を超えたり閉じられなかったりした場合も失敗する。
    if (success) {
        char buffer[4096];
        size_t length = 0;
        while (length < sizeof(buffer)) {
            ssize_t count = read(output[0], buffer + length, sizeof(buffer) - length);
            if (count > 0)
                length += (size_t)count;
            else if (count == 0) {
                buffer[length] = '\0';
                if (!memchr(buffer, '\0', length))
                    result = parse_sleep_disabled(buffer);
                break;
            } else if (errno != EINTR) {
                break;
            }
        }
    }
    close(output[0]);
    return result;
}
