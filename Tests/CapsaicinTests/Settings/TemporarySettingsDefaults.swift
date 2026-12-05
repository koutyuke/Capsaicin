import Foundation
import Testing

struct TemporarySettingsDefaults {
    let defaults: UserDefaults
    private let directory: URL

    init() throws {
        directory = FileManager.default.temporaryDirectory
            .appending(path: "capsaicin-settings-tests-\(UUID().uuidString)", directoryHint: .isDirectory)
        defaults = try #require(UserDefaults(suiteName: directory.appending(path: "defaults").path))
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: false)
    }

    func remove() {
        // 保留中の書き込みが一時フォルダーの削除と競合しないようにする。
        #expect(defaults.synchronize())
        #expect(throws: Never.self) { try FileManager.default.removeItem(at: directory) }
    }
}
