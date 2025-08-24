import Foundation

struct UserProfile: Codable {
    let nickname: String
    let rating: Int?
    let bindQQ: String?
    let importToken: String?
}

struct MusicChart: Codable, Identifiable {
    let id: Int
    let title: String
    let type: String
    let level: [String]
    let ds: [Double]
    let artist: String?
    let genre: String?
    let releaseVersion: String?
}

struct Record: Codable, Identifiable {
    var id: String { "\(musicId)-\(difficultyIndex)" }
    let musicId: Int
    let difficultyIndex: Int
    let achievement: Double
    let fc: String?
    let fs: String?
    let dxScore: Int?
    let playTimestamp: Date?
}

struct ChartStats: Codable {
    struct DifficultyStat: Codable { let difficulty: String; let count: Int; let avgAchievement: Double? }
    let updatedAt: Date
    let stats: [DifficultyStat]
}

struct AliasEntry: Codable { let musicId: Int; let aliases: [String] }
