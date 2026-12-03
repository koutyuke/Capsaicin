import Darwin
import Foundation

public struct IPCEndpoint: Sendable {
    public enum Namespace: Sendable { case release, debug }
    let directory: String
    let socketName: String
    public var socketPath: String {
        directory.isEmpty ? "" : directory + "/" + socketName
    }

    public init(namespace: Namespace) {
        socketName = namespace == .debug ? "ipc.debug.sock" : "ipc.sock"
        let size = confstr(_CS_DARWIN_USER_TEMP_DIR, nil, 0)
        guard size > 1 else {
            directory = ""
            return
        }
        var buffer = [CChar](repeating: 0, count: size)
        guard confstr(_CS_DARWIN_USER_TEMP_DIR, &buffer, size) == size else {
            directory = ""
            return
        }
        let bytes = buffer.prefix { $0 != 0 }.map { UInt8(bitPattern: $0) }
        guard let path = String(validating: bytes, as: UTF8.self), path.hasPrefix("/") else {
            directory = ""
            return
        }
        directory = (path as NSString).appendingPathComponent("io.github.koutyuke.capsaicin")
    }

    init(testDirectory: String) {
        directory = testDirectory
        socketName = "ipc.sock"
    }

    func address() throws -> sockaddr_un {
        var address = sockaddr_un()
        let bytes = Array(socketPath.utf8)
        guard !bytes.isEmpty, !bytes.contains(0), bytes.count < MemoryLayout.size(ofValue: address.sun_path) else {
            throw IPCTransportError.unsafeEndpoint
        }
        address.sun_family = sa_family_t(AF_UNIX)
        address.sun_len = UInt8(MemoryLayout<sockaddr_un>.size)
        withUnsafeMutableBytes(of: &address.sun_path) { $0.copyBytes(from: bytes) }
        return address
    }

    func prepare() throws {
        _ = try address()
        try FileManager.default.createDirectory(
            atPath: directory, withIntermediateDirectories: true, attributes: [.posixPermissions: 0o700],
        )
        var info = stat()
        guard lstat(directory, &info) == 0, info.st_mode & S_IFMT == S_IFDIR,
              info.st_uid == geteuid(), info.st_mode & 0o7777 == 0o700
        else { throw IPCTransportError.unsafeEndpoint }
        if lstat(socketPath, &info) != 0 {
            guard errno == ENOENT else { throw IPCTransportError.system(errno) }
            return
        }
        guard info.st_mode & S_IFMT == S_IFSOCK, info.st_uid == geteuid() else {
            throw IPCTransportError.unsafeEndpoint
        }
        let probe = try IPCSocket()
        try IPCSocket.timeout(probe.descriptor, until: .now() + 0.25)
        do {
            try IPCSocket.connect(probe.descriptor, endpoint: self)
            throw IPCTransportError.alreadyRunning
        } catch IPCTransportError.unavailable(ECONNREFUSED) {
            guard unlink(socketPath) == 0 else { throw IPCTransportError.system(errno) }
        }
    }
}
