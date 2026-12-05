@testable import CapsaicinIPC
import Darwin
import Foundation
import Testing

/// main queue に到達する前の要求だけを止める。ソケットの実装は差し替えない。
private final class HeldIPCHandler: @unchecked Sendable {
    private let lock = NSLock()
    private var body: (@MainActor @Sendable () -> Void)?
    private var arrival: CheckedContinuation<Void, Never>?

    func enqueue(_ body: @escaping @MainActor @Sendable () -> Void) {
        lock.lock()
        self.body = body
        let arrival = arrival
        self.arrival = nil
        lock.unlock()
        arrival?.resume()
    }

    func wait() async {
        await withCheckedContinuation { continuation in
            lock.lock()
            if body != nil {
                lock.unlock(); continuation.resume()
            } else {
                arrival = continuation; lock.unlock()
            }
        }
    }

    @MainActor
    func run() {
        let callback = lock.withLock { let value = body; body = nil; return value }
        callback?()
    }
}

struct IPCServerLifecycleTests {
    @Test("SPEC-CLI-007 期限前に始まった処理は期限後も結果を返す")
    func replyAfterDeadline() async throws {
        let fixture = try IPCTransportFixture()
        let spy = IPCHandlerSpy()
        let server = IPCServer(endpoint: fixture.endpoint, timing: IPCTiming(requestRead: 0.3)) { request in
            Thread.sleep(forTimeInterval: 0.5)
            return spy.handle(request)
        }
        try await server.start()
        do {
            let connection = try await fixture.client().connect()
            await #expect(throws: Never.self) {
                let response = try await connection.request(IPCRequest(command: .status))
                #expect(response.outcome == .status)
            }
            #expect(await spy.calls == 1)
        } catch { await server.stop(); throw error }
        await server.stop()
    }

    @Test("SPEC-CLI-007 停止・世代変更・期限切れの後に古い要求を実行しない", arguments: [false, true])
    func queuedHandler(expire: Bool) async throws {
        let fixture = try IPCTransportFixture()
        let held = HeldIPCHandler()
        let spy = IPCHandlerSpy()
        let server = IPCServer(
            endpoint: fixture.endpoint, timing: IPCTiming(requestRead: 0.08),
            scheduleHandler: held.enqueue, handler: spy.handle,
        )
        try await server.start()
        let descriptor = try fixture.makeRawConnection()
        defer { close(descriptor) }
        try sendRaw(descriptor, IPCCoding.encode(IPCRequest(command: .stop)))
        await held.wait()
        if expire {
            #expect(try receiveRaw(descriptor).isEmpty)
        } else {
            await server.stop()
            // FD が再利用され得る次の世代を開始してから、古い main queue の仕事を取り出す。
            try await server.start()
        }
        await held.run()
        #expect(await spy.calls == 0)
        await server.stop()
    }

    @Test("SPEC-CLI-007 停止を見て処理を取りやめた接続は期限を待たずに閉じる")
    func stopReleasesRejectedHandler() async throws {
        let fixture = try IPCTransportFixture()
        let held = HeldIPCHandler()
        let spy = IPCHandlerSpy()
        let server = IPCServer(endpoint: fixture.endpoint, timing: IPCTiming(),
                               scheduleHandler: held.enqueue, handler: spy.handle)
        try await server.start()
        let descriptor = try fixture.makeRawConnection()
        defer { close(descriptor) }
        try sendRaw(descriptor, IPCCoding.encode(IPCRequest(command: .stop)))
        await held.wait()
        async let stopping: Void = server.stop()
        // listener がソケット名を消した時点で、停止が handler に見える。
        let deadline = ContinuousClock.now + .seconds(1)
        while FileManager.default.fileExists(atPath: fixture.endpoint.socketPath), ContinuousClock.now < deadline {
            try await Task.sleep(for: .milliseconds(10))
        }
        try #require(!FileManager.default.fileExists(atPath: fixture.endpoint.socketPath))
        await held.run()
        let wire = try await ipcBackground { try IPCSocket.read(descriptor, until: .now() + 0.5) }
        #expect(wire.isEmpty)
        #expect(await spy.calls == 0)
        await stopping
    }

    @Test("SPEC-CLI-007 停止は受信中の接続の期限と後片付けを待つ")
    func stopWaitsForConnections() async throws {
        let fixture = try IPCTransportFixture()
        let server = IPCServer(endpoint: fixture.endpoint, timing: IPCTiming(requestRead: 0.08)) { _ in
            IPCResponse(outcome: .status, status: transportStopped)
        }
        try await server.start()
        var clients: [IPCConnection] = []
        for _ in 0 ..< 3 {
            try await clients.append(fixture.client().connect())
        }
        let started = ContinuousClock.now
        await server.stop()
        #expect(started.duration(to: .now) < .seconds(1))
        for connection in clients {
            await connection.close()
        }
        #expect(!FileManager.default.fileExists(atPath: fixture.endpoint.socketPath))
    }
}
