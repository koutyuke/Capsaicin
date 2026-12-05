import Foundation
import Testing

struct CHelperRevisionTests {
    @Test("SPEC-HLP-007 デーモンは空の辞書に、スリープ設定を変えずに失敗と世代を返す")
    func emptyDictionaryReply() throws {
        let root = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
            .deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
        let directory = root.appendingPathComponent(".build/helper-contract/\(UUID().uuidString)")
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        let sources = root.appendingPathComponent("Sources/capsaicin-helper")
        let harness = directory.appendingPathComponent("revision.c")
        let fixture = directory.appendingPathComponent("helper-revision-fixture")
        try revisionHarness.write(to: harness, atomically: true, encoding: .utf8)

        let compile = try CHelperContractTests.run("/usr/bin/xcrun", [
            "--sdk", "macosx", "clang", "-std=c17", "-fblocks", "-Wall", "-Wextra", "-Werror",
            harness.path, sources.appendingPathComponent("request.c").path,
            "-I", sources.path, "-o", fixture.path,
        ])
        try #require(compile.status == 0, "\(compile.output)")
        let result = try CHelperContractTests.run(fixture.path, [])
        #expect(result.status == 0, "\(result.output)")
    }
}

private let revisionHarness = #"""
#include "boot.h"
#include "request.h"
#include <Block.h>
#include <assert.h>
#include <dispatch/dispatch.h>
#include <stdlib.h>
#include <unistd.h>

// 本番の要求ハンドラーだけを動かす。XPC は有効にせず、起動時の処理も実行しない。
static xpc_connection_t listener, peer;
static xpc_handler_t on_listener, on_peer;
static unsigned replies;

static xpc_connection_t fake_listener(const char *name, dispatch_queue_t queue, uint64_t flags) {
    assert(flags == XPC_CONNECTION_MACH_SERVICE_LISTENER);
    (void)name;
    listener = xpc_connection_create(NULL, queue);
    peer = xpc_connection_create(NULL, queue);
    return listener;
}

static void fake_handler(xpc_connection_t connection, xpc_handler_t handler) {
    assert(connection == listener || connection == peer);
    if (connection == listener)
        on_listener = Block_copy(handler);
    else
        on_peer = Block_copy(handler);
}

static void fake_send(xpc_connection_t connection, xpc_object_t reply) {
    assert(connection == peer && ++replies == 1);
    assert(xpc_dictionary_get_count(reply) == 2);
    assert(xpc_get_type(xpc_dictionary_get_value(reply, "success")) == XPC_TYPE_BOOL);
    assert(!xpc_dictionary_get_bool(reply, "success"));
    assert(xpc_get_type(xpc_dictionary_get_value(reply, "revision")) == XPC_TYPE_INT64);
    assert(xpc_dictionary_get_int64(reply, "revision") == 2);
}

static void fake_dispatch_main(void) {
    assert(on_listener);
    on_listener(peer);
    assert(on_peer);
    xpc_object_t request = xpc_dictionary_create_empty();
    on_peer(request);
    assert(replies == 1);
    xpc_release(request);
    exit(EXIT_SUCCESS);
}

// 状態を変える経路に誤って入った場合は、実処理を呼ばず失敗させる。
int cleanup_boot(struct helper_boot *boot, bool *owns) {
    (void)boot;
    (void)owns;
    abort();
}
int helper_read_sleep_disabled(void) { abort(); }
bool helper_set_sleep_disabled(bool enabled) { (void)enabled; abort(); }
bool helper_store_ownership(const struct helper_boot *boot, bool owned) { (void)boot; (void)owned; abort(); }

#define HELPER_SERVICE_NAME "fixture"
#define HELPER_APP_IDENTIFIER "fixture"
#define geteuid() 0
#define xpc_connection_create_mach_service fake_listener
#define xpc_connection_set_peer_team_identity_requirement(connection, identifier) 0
#define xpc_connection_set_event_handler fake_handler
#define xpc_connection_activate(connection) ((void)(connection))
#define xpc_dictionary_create_reply(request) xpc_dictionary_create_empty()
#define xpc_connection_send_message fake_send
#define dispatch_activate(source) ((void)(source))
#define dispatch_main fake_dispatch_main
#include "main.c"
"""#
