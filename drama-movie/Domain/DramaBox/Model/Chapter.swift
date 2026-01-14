import Foundation

struct Chapter: Identifiable {
    let id: String
    let index: Int
    let isCharge: Bool
    let isPay: Bool
    let qualities: [ChapterQuality]
}

struct ChapterQuality: Identifiable {
    let id = UUID()
    let quality: Int
    let size: Int
}
