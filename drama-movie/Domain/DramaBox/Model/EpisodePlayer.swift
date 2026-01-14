import Foundation

struct EpisodePlayer {
    let bookId: String
    let chapterIndex: Int
    let videoUrl: URL?
    let coverURL: URL?
    let unlockedNow: Bool
    let isCharge: Bool
    let qualities: [EpisodeQuality]
}

struct EpisodeQuality: Identifiable {
    let id = UUID()
    let quality: Int
    let videoPath: URL?
    let isDefault: Bool
    let isVip: Bool
}
