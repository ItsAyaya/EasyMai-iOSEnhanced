import Foundation

/// 简单 JSON 磁盘持久化封装
struct DiskStore {
    let folder: URL
    let fm = FileManager.default

    init(subfolder: String = "DataCache") {
        let base = fm.urls(for: .cachesDirectory, in: .userDomainMask).first!
        folder = base.appendingPathComponent(subfolder, isDirectory: true)
        try? fm.createDirectory(at: folder, withIntermediateDirectories: true)
    }

    func url(for key: String) -> URL { folder.appendingPathComponent(key) }

    func write<T: Encodable>(_ value: T, key: String) throws {
        let data = try JSONEncoder().encode(value)
        try data.write(to: url(for: key), options: .atomic)
    }

    func read<T: Decodable>(_ type: T.Type, key: String) -> T? {
        let file = url(for: key)
        guard fm.fileExists(atPath: file.path) else { return nil }
        do { return try JSONDecoder().decode(T.self, from: Data(contentsOf: file)) } catch { return nil }
    }

    func remove(_ key: String) { try? fm.removeItem(at: url(for: key)) }
}
