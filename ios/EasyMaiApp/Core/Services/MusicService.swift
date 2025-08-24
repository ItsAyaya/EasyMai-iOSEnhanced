import Foundation

actor MusicService {
    private let api: APIClient
    private let memory: InMemoryCache
    private let disk: DiskStore
    private let cacheKey = "music.json"
    private let ossURL = URL(string: "https://oss.lista233.cn/music.json")!

    init(api: APIClient, cache: InMemoryCache, disk: DiskStore) {
        self.api = api; self.memory = cache; self.disk = disk
    }

    func loadCached() -> [MusicChart]? {
        if let mem = memory.get("music_all") as? [MusicChart] { return mem }
        if let diskData = disk.read([MusicChart].self, key: cacheKey) {
            memory.set("music_all", value: diskData)
            return diskData
        }
        return nil
    }

    func fetchRemoteIfNeeded(force: Bool, remoteVersion: String?, localVersion: String?) async throws -> [MusicChart] {
        if !force, let lv = localVersion, let rv = remoteVersion, lv == rv, let cached = loadCached() { return cached }
        // 优先从 OSS 静态资源获取，失败回退 DivingFish API
        do {
            let (data, resp) = try await URLSession.shared.data(from: ossURL)
            guard let http = resp as? HTTPURLResponse, (200..<300).contains(http.statusCode) else { throw URLError(.badServerResponse) }
            let decoded = try JSONDecoder().decode([MusicChart].self, from: data)
            try? disk.write(decoded, key: cacheKey)
            memory.set("music_all", value: decoded)
            return decoded
        } catch {
            let ep = Endpoint(path: "/api/maimaidxprober/music_data")
            let charts = try await api.send(ep, as: [MusicChart].self)
            try? disk.write(charts, key: cacheKey)
            memory.set("music_all", value: charts)
            return charts
        }
    }

    func all() async throws -> [MusicChart] {
        if let cached = loadCached() { return cached }
        return try await fetchRemoteIfNeeded(force: true, remoteVersion: nil, localVersion: nil)
    }
}

