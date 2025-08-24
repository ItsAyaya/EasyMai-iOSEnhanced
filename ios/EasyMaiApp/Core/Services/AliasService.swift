import Foundation

actor AliasService {
    private let session = URLSession.shared
    private let disk: DiskStore
    private let memory = InMemoryCache()
    private let aliasURL = URL(string: "https://oss.lista233.cn/alias.json")!
    private let cacheKey = "alias.json"

    init(disk: DiskStore) { self.disk = disk }

    func loadCached() -> [AliasEntry]? {
        memory.get("alias_all") as? [AliasEntry] ?? disk.read([AliasEntry].self, key: cacheKey)
    }

    func fetchRemoteIfNeeded(force: Bool, remoteVersion: String?, localVersion: String?) async throws -> [AliasEntry] {
        if !force, let lv = localVersion, let rv = remoteVersion, lv == rv, let cached = loadCached() { return cached }
        let (data, resp) = try await session.data(from: aliasURL)
        guard let http = resp as? HTTPURLResponse, (200..<300).contains(http.statusCode) else { throw URLError(.badServerResponse) }
        let decoded = try JSONDecoder().decode([AliasEntry].self, from: data)
        try? disk.write(decoded, key: cacheKey)
        memory.set("alias_all", value: decoded)
        return decoded
    }
}
