@testable import CapsaicinIPC
import Darwin
import Foundation
import Testing

struct IPCEndpointTests {
    @Test("SPEC-CLI-004 接続できない古いソケットを取り除き、活動中のソケットは消さない", arguments: [false, true])
    func staleVersusActive(active: Bool) async throws {
        let fixture = try IPCTransportFixture()
        let descriptor = try fixture.staleSocket(listening: active)
        if !active {
            close(descriptor)
        }
        let server = IPCServer(endpoint: fixture.endpoint) { _ in
            IPCResponse(outcome: .status, status: transportStopped)
        }
        if active {
            await #expect(throws: IPCTransportError.alreadyRunning) { try await server.start() }
            #expect(FileManager.default.fileExists(atPath: fixture.endpoint.socketPath))
            close(descriptor)
        } else {
            try await server.start()
            let connection = try await fixture.client().connect()
            #expect(try await connection.request(IPCRequest(command: .status)).outcome == .status)
            await server.stop()
        }
    }

    @Test("SPEC-CLI-007 ソケット名の通常ファイルと symlink を変更も削除もしない", arguments: [false, true])
    func unexpectedTarget(symlink: Bool) async throws {
        let fixture = try IPCTransportFixture()
        try FileManager.default.createDirectory(
            atPath: fixture.endpoint.directory, withIntermediateDirectories: true,
            attributes: [.posixPermissions: 0o700],
        )
        let target = fixture.root.appending(path: "untouched")
        try Data("keep".utf8).write(to: target)
        if symlink {
            try FileManager.default.createSymbolicLink(
                atPath: fixture.endpoint.socketPath,
                withDestinationPath: target.path,
            )
        } else {
            try Data("keep".utf8).write(to: URL(filePath: fixture.endpoint.socketPath))
        }
        let server = IPCServer(endpoint: fixture.endpoint) { _ in
            IPCResponse(outcome: .status, status: transportStopped)
        }
        await #expect(throws: IPCTransportError.unsafeEndpoint) { try await server.start() }
        #expect(try Data(contentsOf: target) == Data("keep".utf8))
        #expect(try Data(contentsOf: URL(filePath: fixture.endpoint.socketPath)) == Data("keep".utf8))
    }

    @Test("SPEC-CLI-007 利用者専用でないディレクトリと symlink は拒む", arguments: [false, true])
    func unsafeDirectory(symlink: Bool) async throws {
        let fixture = try IPCTransportFixture()
        if symlink {
            try FileManager.default.createSymbolicLink(
                atPath: fixture.endpoint.directory,
                withDestinationPath: fixture.root.path,
            )
        } else {
            try FileManager.default.createDirectory(
                atPath: fixture.endpoint.directory, withIntermediateDirectories: true,
                attributes: [.posixPermissions: 0o755],
            )
        }
        let server = IPCServer(endpoint: fixture.endpoint) { _ in
            IPCResponse(outcome: .status, status: transportStopped)
        }
        await #expect(throws: IPCTransportError.unsafeEndpoint) { try await server.start() }
    }

    @Test("SPEC-CLI-007 空のディレクトリ、NUL、sun_path に収まらないパスは拒む", arguments: [
        "", "/bad\0path", "/" + String(repeating: "あ", count: 40),
    ])
    func unsafePath(path: String) {
        #expect(throws: IPCTransportError.unsafeEndpoint) { try IPCEndpoint(testDirectory: path).address() }
    }

    @Test("SPEC-CLI-004 Debug と Release のソケットは利用者ごとの一時フォルダーに収まる", arguments: [
        IPCEndpoint.Namespace.release, .debug,
    ])
    func namespaces(namespace: IPCEndpoint.Namespace) throws {
        let size = confstr(_CS_DARWIN_USER_TEMP_DIR, nil, 0)
        try #require(size > 1)
        var buffer = [CChar](repeating: 0, count: size)
        try #require(confstr(_CS_DARWIN_USER_TEMP_DIR, &buffer, size) == size)
        let bytes = buffer.dropLast().map { UInt8(bitPattern: $0) }
        let path = try #require(String(validating: bytes, as: UTF8.self))
        let socketName = namespace == .debug ? "ipc.debug.sock" : "ipc.sock"
        let expected = URL(filePath: path)
            .appending(component: "io.github.koutyuke.capsaicin")
            .appending(component: socketName)
        let endpoint = IPCEndpoint(namespace: namespace)
        #expect(endpoint.socketPath == expected.path)
        #expect(!endpoint.socketPath.hasPrefix("/private/tmp/"))
        #expect(throws: Never.self) { try endpoint.address() }
    }
}
