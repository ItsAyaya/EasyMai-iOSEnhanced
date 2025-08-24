import Foundation

actor ChartStatsService {
    private let session = URLSession.shared
    private let disk: DiskStore
    private let memory = InMemoryCache()
    private let statsURL = URL(string: "https://oss.lista233.cn/chart.json")!
    private let cacheKey = "chart.json"

    init(disk: DiskStore) { self.disk = disk }

    func loadCached() -> ChartStats? { memory.get("chart_stats") as? ChartStats ?? disk.read(ChartStats.self, key: cacheKey) }

    func fetchRemoteIfNeeded(force: Bool) async throws -> ChartStats {
        if !force, let cached = loadCached() { return cached }
        let (data, resp) = try await session.data(from: statsURL)
        guard let http = resp as? HTTPURLResponse, (200..<300).contains(http.statusCode) else { throw URLError(.badServerResponse) }
        let decoded = try JSONDecoder().decode(ChartStats.self, from: data)
        try? disk.write(decoded, key: cacheKey)
        memory.set("chart_stats", value: decoded)
        return decoded
    }
}
