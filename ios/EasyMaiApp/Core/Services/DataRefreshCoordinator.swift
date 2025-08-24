import Foundation

/// 聚合刷新：音乐 / 别名 / 统计
actor DataRefreshCoordinator {
    private let versionService: VersionService
    private let musicService: MusicService
    private let aliasService: AliasService
    private let chartStatsService: ChartStatsService
    private let disk: DiskStore
    private let metaKey = "local-meta.json"

    struct LocalMeta: Codable { var musicVersion: String?; var aliasVersion: String?; var updatedAt: Date = Date() }
    private var meta: LocalMeta

    init(versionService: VersionService, musicService: MusicService, aliasService: AliasService, chartStatsService: ChartStatsService, disk: DiskStore) {
        self.versionService = versionService
        self.musicService = musicService
        self.aliasService = aliasService
        self.chartStatsService = chartStatsService
        self.disk = disk
        self.meta = disk.read(LocalMeta.self, key: metaKey) ?? LocalMeta()
    }

    @discardableResult
    func refreshAll(force: Bool = false) async -> [String: Bool] {
        var result: [String: Bool] = ["version": false, "music": false, "alias": false, "chart": false]
        let remoteVersion: RemoteVersionFile?
        do {
            remoteVersion = try await versionService.fetchRemote(); result["version"] = true
        } catch { remoteVersion = nil }

        async let musicTask: Void = {
            do {
                _ = try await musicService.fetchRemoteIfNeeded(force: force, remoteVersion: remoteVersion?.music, localVersion: meta.musicVersion)
                result["music"] = true
                meta.musicVersion = remoteVersion?.music ?? meta.musicVersion
            } catch { }
        }()

        async let aliasTask: Void = {
            do {
                _ = try await aliasService.fetchRemoteIfNeeded(force: force, remoteVersion: remoteVersion?.alias, localVersion: meta.aliasVersion)
                result["alias"] = true
                meta.aliasVersion = remoteVersion?.alias ?? meta.aliasVersion
            } catch { }
        }()

        async let chartTask: Void = {
            do { _ = try await chartStatsService.fetchRemoteIfNeeded(force: force); result["chart"] = true } catch { }
        }()

        _ = await (musicTask, aliasTask, chartTask)
        try? disk.write(meta, key: metaKey)
        return result
    }
}
