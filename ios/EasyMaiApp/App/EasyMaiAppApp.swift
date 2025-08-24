import SwiftUI

@main
struct EasyMaiAppApp: App {
    @StateObject private var appEnv = AppEnvironment.bootstrap()
    
    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(appEnv)
                .environmentObject(appEnv.authViewModel)
                .onContinueUserActivity(NSUserActivity.ActivityType.searchSongIntent, perform: handleUserActivity(_:))
        }
    }
    
    private func handleUserActivity(_ activity: NSUserActivity) {
        guard let search = activity.userInfo?["query"] as? String else { return }
        appEnv.router.route = .searchSongs(keyword: search)
    }
}
