import SwiftUI

struct RootView: View {
    @EnvironmentObject var env: AppEnvironment
    @EnvironmentObject var authVM: AuthViewModel

    var body: some View {
        Group {
            switch env.router.route {
            case .home:
                if authVM.loggedIn { HomeView() } else { LoginView() }
            case .login:
                LoginView()
            case .searchSongs(let keyword):
                SearchSongsView(keyword: keyword)
            }
        }
        .animation(.default, value: env.router.route)
    }
}

struct HomeView: View {
    @EnvironmentObject var env: AppEnvironment
    @State private var isRefreshing = false
    var body: some View {
        NavigationView {
            List {
                Section {
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("数据状态").font(.headline)
                            if let t = env.lastRefreshAt { Text("上次刷新: \(t, formatter: dateFormatter)").font(.caption).foregroundColor(.secondary) }
                            if !env.lastRefreshResult.isEmpty {
                                let ok = env.lastRefreshResult.filter { $0.value }.count
                                Text("成功: \(ok)/\(env.lastRefreshResult.count)").font(.caption2)
                            }
                        }
                        Spacer()
                        if isRefreshing { ProgressView() }
                        Button("刷新") {
                            Task { await manualRefresh() }
                        }
                        .disabled(isRefreshing)
                    }
                }
                Section(header: Text("功能")) {
                    NavigationLink("搜索歌曲", destination: SearchSongsView(keyword: ""))
                }
            }
            .navigationTitle("主页")
        }
    }

    private func manualRefresh() async {
        isRefreshing = true
        await env.refresh(force: true)
        isRefreshing = false
    }
}

private let dateFormatter: DateFormatter = {
    let df = DateFormatter()
    df.dateFormat = "yyyy-MM-dd HH:mm:ss"
    return df
}()
}

struct SearchSongsView: View {
    @State var keyword: String
    @State private var results: [MusicChart] = []
    @EnvironmentObject var env: AppEnvironment

    var body: some View {
        VStack {
            TextField("搜索曲名/别名", text: $keyword)
                .textFieldStyle(RoundedBorderTextFieldStyle())
                .onSubmit { Task { await search() } }
            List(results) { chart in
                VStack(alignment: .leading) {
                    Text(chart.title).font(.headline)
                    Text(chart.type).font(.subheadline).foregroundColor(.secondary)
                }
            }
        }.padding()
        .task { if !keyword.isEmpty { await search() } }
    }

    private func search() async {
        guard !keyword.isEmpty else { results = []; return }
        do {
            let all = try await env.musicService.all()
            let lower = keyword.lowercased()
            results = all.filter { $0.title.lowercased().contains(lower) }
        } catch {
            // TODO: 错误处理 UI
        }
    }
}
