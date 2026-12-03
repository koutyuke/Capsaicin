import CapsaicinPlatform
import Darwin
import Dispatch
import Foundation
import Testing

struct TerminationSignalTests {
    @Test("SPEC-LCY-002 SIGTERM で後片付けを待ち、終了処理を一度だけ呼ぶ")
    func handlesSIGTERMOnce() async {
        // SIGTERM の設定がほかのテストに影響しないよう、子プロセスに分ける。
        await #expect(processExitsWith: .success) {
            await Self.sendSIGTERM()
        }
    }

    @MainActor
    private static func sendSIGTERM() async {
        let (terminations, continuation) = AsyncStream<Void>.makeStream()
        var calls = 0
        let source = TerminationSignal.makeSource {
            calls += 1
            // AppKit の終了処理と同じように、ランループを回しながら後片付けを待つ。
            var cleanupFinished = false
            Task { cleanupFinished = true }
            let deadline = Date(timeIntervalSinceNow: 2)
            while !cleanupFinished, Date() < deadline {
                _ = RunLoop.current.run(mode: .default, before: deadline)
            }
            precondition(cleanupFinished, "メインアクターの後片付けが完了する")
            continuation.yield()
        }
        // 監視の登録後に送って、登録前に取りこぼさないようにする。
        source.setRegistrationHandler {
            precondition(kill(getpid(), SIGTERM) == 0)
        }
        DispatchQueue.global().asyncAfter(deadline: .now() + .seconds(5)) {
            fatalError("SIGTERM の終了処理が完了しなかった")
        }
        source.activate()

        var iterator = terminations.makeAsyncIterator()
        _ = await iterator.next()
        precondition(source.isCancelled, "終了処理の前に SIGTERM の監視を止める")
        precondition(kill(getpid(), SIGTERM) == 0)
        precondition(calls == 1, "終了処理のクロージャーが一度だけ呼ばれる")
    }
}
