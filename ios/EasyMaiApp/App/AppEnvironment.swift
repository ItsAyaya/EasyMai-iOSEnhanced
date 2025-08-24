import Foundation
import SwiftUI

final class AppEnvironment: ObservableObject {
    let apiClient: APIClient
    let authService: AuthService
    let musicService: MusicService
    let aliasService: AliasService
    let chartStatsService: ChartStatsService
    let versionService: VersionService
    let refreshCoordinator: DataRefreshCoordinator
    let siriShortcutManager: SiriShortcutManager
    @Published var router: Router = .init()
    @Published var authViewModel: AuthViewModel
    @Published var lastRefreshResult: [String: Bool] = [:]
    @Published var lastRefreshAt: Date? = nil

    init(apiClient: APIClient,
         authService: AuthService,
         musicService: MusicService,
         aliasService: AliasService,
         chartStatsService: ChartStatsService,
         versionService: VersionService,
         refreshCoordinator: DataRefreshCoordinator,
         siri: SiriShortcutManager) {
        self.apiClient = apiClient
        self.authService = authService
        self.musicService = musicService
        self.aliasService = aliasService
        self.chartStatsService = chartStatsService
        self.versionService = versionService
        self.refreshCoordinator = refreshCoordinator
        self.siriShortcutManager = siri
        self.authViewModel = AuthViewModel(authService: authService)
        Task { await initialRefresh() }
    }

    private func initialRefresh() async {
        await refresh(force: false)
        schedulePeriodicRefresh()
    }

    private func schedulePeriodicRefresh() {
        // 仅简单 Timer；生产可用 BGTaskScheduler
        Timer.scheduledTimer(withTimeInterval: 60 * 60, repeats: true) { _ in
            Task { [weak self] in
                guard let self else { return }
                await self.refresh(force: false)
            }
        }
    }

    @MainActor
    func markResult(_ result: [String: Bool]) {
        self.lastRefreshResult = result
        self.lastRefreshAt = Date()
    }

    /// 供 UI 触发的手动刷新
    func refresh(force: Bool) async {
        let result = await refreshCoordinator.refreshAll(force: force)
        await MainActor.run { self.markResult(result) }
    }

    static func bootstrap() -> AppEnvironment {
        let disk = DiskStore()
        let api = APIClient(env: .production)
        let auth = AuthService(api: api)
        let music = MusicService(api: api, cache: InMemoryCache(), disk: disk)
        let alias = AliasService(disk: disk)
        let chart = ChartStatsService(disk: disk)
        let version = VersionService(disk: disk)
        let coordinator = DataRefreshCoordinator(versionService: version, musicService: music, aliasService: alias, chartStatsService: chart, disk: disk)
        let siri = SiriShortcutManager()
        return AppEnvironment(apiClient: api,
                              authService: auth,
                              musicService: music,
                              aliasService: alias,
                              chartStatsService: chart,
                              versionService: version,
                              refreshCoordinator: coordinator,
                              siri: siri)
    }
}

// Simple Router skeleton
final class Router: ObservableObject {
    enum Route: Equatable {
        case home
        case login
        case searchSongs(keyword: String)
    }
    @Published var route: Route = .home
}
