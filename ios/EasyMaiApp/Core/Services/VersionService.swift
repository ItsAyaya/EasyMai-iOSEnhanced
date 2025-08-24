import Foundation

/// 版本文件结构（假设远端 version.json 格式，可按实际调整）
struct RemoteVersionFile: Codable {
    let music: String?
    let alias: String?
    let chart: String?
    let updatedAt: String?
}

actor VersionService {
    private let session: URLSession = .shared
    private let versionURL = URL(string: "https://oss.lista233.cn/version.json")!
    private let disk: DiskStore
    private let versionCacheKey = "version.json"

    private(set) var cached: RemoteVersionFile?

    init(disk: DiskStore) {
        self.disk = disk
        self.cached = disk.read(RemoteVersionFile.self, key: versionCacheKey)
    }

    func fetchRemote() async throws -> RemoteVersionFile {
        let (data, resp) = try await session.data(from: versionURL)
        guard let http = resp as? HTTPURLResponse, (200..<300).contains(http.statusCode) else { throw URLError(.badServerResponse) }
        let decoded = try JSONDecoder().decode(RemoteVersionFile.self, from: data)
        cached = decoded
        try? disk.write(decoded, key: versionCacheKey)
        return decoded
    }
}
