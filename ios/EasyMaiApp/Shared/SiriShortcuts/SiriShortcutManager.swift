import Foundation
import Intents

@MainActor
final class SiriShortcutManager: ObservableObject {
    func donateSearchIntent(exampleKeyword: String = "初音未来") {
        let intent = SearchSongIntent()
        intent.query = exampleKeyword
        intent.suggestedInvocationPhrase = "查找舞萌歌曲"
        let interaction = INInteraction(intent: intent, response: nil)
        interaction.donate { error in
            if let error = error { print("Siri 捐献失败: \(error)") }
        }
    }
}

// MARK: - Intent 标识扩展
extension NSUserActivity.ActivityType {
    static let searchSongIntent = "SearchSongIntentActivity"
}
