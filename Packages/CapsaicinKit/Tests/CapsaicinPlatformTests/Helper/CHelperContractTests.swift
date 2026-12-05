import Foundation
import Testing

struct CHelperContractTests {
    @Test("SPEC-HLP-002 要求の形式、管理者の判定と所有の調停、pmset の実行契約を確かめる")
    func commandContract() throws {
        let root = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
            .deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
        let directory = root.appendingPathComponent(".build/helper-contract/\(UUID().uuidString)")
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        let sources = root.appendingPathComponent("Sources/capsaicin-helper")
        let request = directory.appendingPathComponent("request.o")
        let power = directory.appendingPathComponent("power.o")
        let harness = directory.appendingPathComponent("harness.c")
        let fixture = directory.appendingPathComponent("helper-contract-fixture")
        try contractHarness.write(to: harness, atomically: true, encoding: .utf8)

        // 本番の入口と記録の書き込みはリンクせず、調停には観測値と操作の偽物を渡す。
        let flags = ["--sdk", "macosx", "clang", "-std=c17", "-fblocks", "-Wall", "-Wextra", "-Werror"]
        let requestCompile = try Self.run("/usr/bin/xcrun", flags + [
            "-Dhelper_read_sleep_disabled=fake_read_sleep_disabled",
            "-Dhelper_set_sleep_disabled=fake_set_sleep_disabled",
            "-Dhelper_store_ownership=fake_store_ownership", "-Dmbr_uid_to_uuid=fake_uid_to_uuid",
            "-Dmbr_gid_to_uuid=fake_gid_to_uuid", "-Dmbr_check_membership=fake_check_membership",
            "-c", sources.appendingPathComponent("request.c").path, "-o", request.path,
        ])
        try #require(requestCompile.status == 0, "\(requestCompile.output)")
        try Self.requireSymbols(in: request, allowed: [
            "___dso_handle", "___stack_chk_fail", "___stack_chk_guard", "__os_log_default", "__os_log_error_impl",
            "__xpc_type_dictionary", "__xpc_type_string", "_fake_check_membership", "_fake_gid_to_uuid",
            "_fake_read_sleep_disabled", "_fake_set_sleep_disabled", "_fake_store_ownership", "_fake_uid_to_uuid",
            "_memcmp", "_os_log_type_enabled", "_xpc_dictionary_get_count", "_xpc_dictionary_get_value",
            "_xpc_get_type", "_xpc_string_get_length", "_xpc_string_get_string_ptr",
        ])
        let powerCompile = try Self.run("/usr/bin/xcrun", flags + [
            "-Dposix_spawn=fake_posix_spawn", "-Dwaitpid=fake_waitpid",
            "-c", sources.appendingPathComponent("power.c").path, "-o", power.path,
        ])
        try #require(powerCompile.status == 0, "\(powerCompile.output)")
        try Self.requireSymbols(in: power, allowed: [
            "___chkstk_darwin", "___error", "___stack_chk_fail", "___stack_chk_guard", "_clock_gettime_nsec_np",
            "_close",
            "_fake_posix_spawn", "_fake_waitpid", "_fcntl", "_kevent", "_kill", "_kqueue", "_memchr", "_pipe",
            "_posix_spawn_file_actions_addclose", "_posix_spawn_file_actions_adddup2",
            "_posix_spawn_file_actions_destroy", "_posix_spawn_file_actions_init", "_read", "_strcmp", "_strlen",
            "_strsep", "_strtok_r",
        ], required: ["_fake_posix_spawn", "_fake_waitpid"])
        let link = try Self.run("/usr/bin/xcrun", flags + [
            request.path, power.path, harness.path, "-I", sources.path, "-o", fixture.path,
        ])
        try #require(link.status == 0, "\(link.output)")
        let result = try Self.run(fixture.path, [])
        #expect(result.status == 0, "\(result.output)")
    }

    private static func requireSymbols(in object: URL, allowed: Set<String>, required: Set<String> = []) throws {
        let symbols = try run("/usr/bin/xcrun", ["nm", "-u", "-j", object.path])
        try #require(symbols.status == 0)
        let undefined = Set(symbols.output.split(whereSeparator: \.isWhitespace).map(String.init))
        // 置換されていないプロセス起動が増えた場合は、fixture をリンクする前に止める。
        try #require(undefined.isSubset(of: allowed) && required.isSubset(of: undefined), "\(undefined)")
    }

    static func run(_ executable: String, _ arguments: [String]) throws -> (status: Int32, output: String) {
        let process = Process()
        process.executableURL = URL(fileURLWithPath: executable)
        process.arguments = arguments
        process.environment = ["PATH": "/untrusted", "IFS": "on", "CAPSAICIN_HELPER_TEST": "inherited"]
        let pipe = Pipe()
        process.standardOutput = pipe
        process.standardError = pipe
        try process.run()
        let data = pipe.fileHandleForReading.readDataToEndOfFile()
        process.waitUntilExit()
        return try (process.terminationStatus, #require(String(data: data, encoding: .utf8)))
    }
}

private let contractHarness = #"""
#include "boot.h"
#include "request.h"
#include <assert.h>
#include <errno.h>
#include <membership.h>
#include <signal.h>
#include <spawn.h>
#include <string.h>
#include <sys/wait.h>
#include <time.h>

static const char *expected;
static const char *output;
static const char *child = "/usr/bin/true";
static int spawn_error;
static bool interrupt_wait;
static pid_t spawned;

int fake_posix_spawn(pid_t *pid, const char *path, const posix_spawn_file_actions_t *actions,
                     const posix_spawnattr_t *attributes, char *const argv[], char *const envp[]) {
    assert(!strcmp(path, "/usr/bin/pmset") && !strcmp(argv[0], path));
    assert(attributes == NULL && envp && envp[0] == NULL);
    if (actions) {
        assert(output && !strcmp(argv[1], "-g") && argv[2] == NULL);
        char *arguments[] = {"/usr/bin/printf", "%s", (char *)output, NULL};
        return posix_spawn(pid, arguments[0], actions, NULL, arguments, envp);
    }
    assert(expected && !strcmp(argv[1], "-a") && !strcmp(argv[2], "disablesleep"));
    assert(!strcmp(argv[3], expected) && argv[4] == NULL);
    if (spawn_error)
        return spawn_error;
    char *arguments[] = {(char *)child, NULL, NULL};
    if (!strcmp(child, "/bin/sleep"))
        arguments[1] = "60";
    int result = posix_spawn(pid, child, NULL, NULL, arguments, envp);
    if (!result)
        spawned = *pid;
    return result;
}

pid_t fake_waitpid(pid_t pid, int *status, int options) {
    if (interrupt_wait) {
        interrupt_wait = false;
        errno = EINTR;
        return -1;
    }
    return waitpid(pid, status, options);
}

static unsigned checks;
static int membership_error;
static int reading;
static unsigned reads, raises, lowers, saves, removals;
static bool set_succeeds = true;
static bool save_succeeds = true;

int fake_uid_to_uuid(uid_t uid, uuid_t user) {
    assert(uid == 501 || uid == 502 || uid == 503);
    if (uid == 503)
        return ENOENT;
    memset(user, 0, sizeof(uuid_t));
    user[0] = uid == 501;
    return 0;
}

int fake_gid_to_uuid(gid_t gid, uuid_t group) {
    assert(gid == 80);
    memset(group, 0, sizeof(uuid_t));
    group[0] = 80;
    return 0;
}

int fake_check_membership(const uuid_t user, const uuid_t group, int *member) {
    assert(group[0] == 80);
    ++checks;
    *member = user[0];
    return membership_error;
}

int fake_read_sleep_disabled(void) {
    ++reads;
    return reading;
}

bool fake_set_sleep_disabled(bool disabled) {
    if (disabled)
        ++raises;
    else
        ++lowers;
    if (set_succeeds)
        reading = disabled;
    return set_succeeds;
}

bool fake_store_ownership(const struct helper_boot *boot, bool owned) {
    assert(boot->directory == -1);
    if (owned)
        ++saves;
    else
        ++removals;
    return !owned || save_succeeds;
}

static void arbitration(void) {
    const struct helper_boot boot = {.directory = -1};
    struct helper_state state = {0};
    bool first = false, second = false;
    assert(helper_uid_is_admin(501) && !helper_uid_is_admin(502) && !helper_uid_is_admin(503));
    membership_error = EIO;
    assert(!helper_uid_is_admin(501));
    membership_error = 0;
    assert(!helper_add_request(&state, &first, 502, &boot) && !first && !reads && !raises);
    assert(helper_add_request(&state, &first, 501, &boot) && first && state.request_count == 1);
    assert(state.owns_sleep_disabled && reads == 1 && raises == 1 && saves == 1);
    unsigned checks_after_first = checks;
    assert(helper_add_request(&state, &first, 502, &boot) && state.request_count == 1 && reads == 2);
    reading = -1;
    assert(!helper_add_request(&state, &first, 502, &boot) && first && state.request_count == 1);
    assert(checks == checks_after_first);
    reading = 1;
    assert(helper_add_request(&state, &second, 501, &boot) && second && state.request_count == 2);
    assert(reads == 4 && raises == 1 && saves == 1);
    assert(helper_remove_request(&state, &first, &boot) && !first && state.request_count == 1 && lowers == 0);
    checks_after_first = checks;
    assert(helper_remove_request(&state, &second, &boot) && !second && state.request_count == 0);
    assert(checks == checks_after_first && !state.owns_sleep_disabled && lowers == 1 && removals == 1);
    assert(helper_remove_request(&state, &second, &boot) && lowers == 1);

    reading = 1;
    assert(helper_add_request(&state, &first, 501, &boot) && !state.owns_sleep_disabled);
    assert(helper_remove_request(&state, &first, &boot) && reading == 1 && lowers == 1);

    reading = -1;
    assert(!helper_add_request(&state, &first, 501, &boot) && !first && state.request_count == 0 && raises == 1);
    reading = 0;
    set_succeeds = false;
    // 所有を記録してから立てる。立てられなくても所有は残し、下ろし直せるようにする。
    assert(!helper_add_request(&state, &first, 501, &boot) && !first && state.owns_sleep_disabled);
    assert(saves == 2 && raises == 2 && lowers == 1);
    set_succeeds = true;
    assert(helper_clear_owned_sleep(&state, &boot) && !state.owns_sleep_disabled && lowers == 2 && removals == 2);
    assert(helper_add_request(&state, &first, 501, &boot) && state.owns_sleep_disabled && saves == 3);
    set_succeeds = false;
    assert(!helper_remove_request(&state, &first, &boot) && !first && !state.request_count);
    assert(state.owns_sleep_disabled && lowers == 3 && removals == 2);
    assert(helper_remove_request(&state, &first, &boot) && lowers == 3);
    set_succeeds = true;
    assert(helper_clear_owned_sleep(&state, &boot) && !state.owns_sleep_disabled && lowers == 4 && removals == 3);

    assert(helper_add_request(&state, &first, 501, &boot) && state.request_count == 1);
    assert(helper_clear_owned_sleep(&state, &boot) && !state.owns_sleep_disabled && reading == 0);
    assert(helper_remove_request(&state, &first, &boot) && lowers == 5);

    save_succeeds = false;
    unsigned raises_before = raises;
    assert(!helper_add_request(&state, &first, 501, &boot));
    assert(!first && !state.request_count && !state.owns_sleep_disabled && reading == 0 && raises == raises_before);
}

static void power_commands(void) {
    expected = "1";
    assert(helper_set_sleep_disabled(true));
    expected = "0";
    interrupt_wait = true;
    assert(helper_set_sleep_disabled(false) && !interrupt_wait);
    spawn_error = EACCES;
    assert(!helper_set_sleep_disabled(false));
    spawn_error = 0;
    child = "/usr/bin/false";
    assert(!helper_set_sleep_disabled(false));
    child = "/bin/sleep";
    uint64_t started = clock_gettime_nsec_np(CLOCK_UPTIME_RAW);
    assert(!helper_set_sleep_disabled(false));
    assert(clock_gettime_nsec_np(CLOCK_UPTIME_RAW) - started < UINT64_C(5000000000));
    assert(waitpid(spawned, NULL, WNOHANG) == -1 && errno == ECHILD);

    output = "System-wide power settings:\n SleepDisabled\t\t1\nCurrently in use:\n sleep 3\n";
    assert(helper_read_sleep_disabled() == 1);
    output = " SleepDisabled 0";
    assert(helper_read_sleep_disabled() == 0);
    const char *invalid[] = {"", " sleep 0", "SleepDisabled", "SleepDisabled 2", "SleepDisabled 10",
                             "SleepDisabled 1 extra", "SleepDisabled 1\nSleepDisabled 0"};
    for (unsigned i = 0; i < sizeof(invalid) / sizeof(invalid[0]); ++i) {
        output = invalid[i];
        assert(helper_read_sleep_disabled() == -1);
    }
}

static void rejected(xpc_object_t request) {
    assert(helper_request_command(request) == HELPER_COMMAND_INVALID);
    xpc_release(request);
}

static void request_dictionary(void) {
    xpc_object_t request = xpc_dictionary_create_empty();
    xpc_dictionary_set_string(request, "command", "on");
    assert(helper_request_command(request) == HELPER_COMMAND_ON);
    xpc_dictionary_set_string(request, "command", "off");
    assert(helper_request_command(request) == HELPER_COMMAND_OFF);
    xpc_release(request);
    const char *invalid[] = {"", "ON", "OFF", "On", "off ", " on", "on\n", "on;off", "$(on)", "--on"};
    for (unsigned i = 0; i < sizeof(invalid) / sizeof(invalid[0]); ++i) {
        request = xpc_dictionary_create_empty();
        xpc_dictionary_set_string(request, "command", invalid[i]);
        rejected(request);
    }
    request = xpc_dictionary_create_empty();
    rejected(request);
    request = xpc_dictionary_create_empty();
    xpc_dictionary_set_string(request, "command", "on");
    xpc_dictionary_set_string(request, "path", "/untrusted");
    rejected(request);
    xpc_object_t values[] = {xpc_bool_create(true), xpc_int64_create(1), xpc_double_create(1),
                            xpc_data_create("on", 2), xpc_array_create_empty(), xpc_dictionary_create_empty()};
    for (unsigned i = 0; i < sizeof(values) / sizeof(values[0]); ++i) {
        request = xpc_dictionary_create_empty();
        xpc_dictionary_set_value(request, "command", values[i]);
        xpc_release(values[i]);
        rejected(request);
    }
    rejected(xpc_array_create_empty());
    rejected(xpc_string_create("on"));
}

int main(void) {
    request_dictionary();
    arbitration();
    power_commands();
    return 0;
}
"""#
