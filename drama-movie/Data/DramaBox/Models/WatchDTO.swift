import Foundation

struct WatchResponseDTO: Decodable {
    let success: Bool
    let data: WatchDataDTO?
}

struct WatchDataDTO: Decodable {
    let bookId: String
    let chapterIndex: Int
    let videoUrl: String
    let qualities: [WatchQualityDTO]
    let cover: String?
    let unlockedNow: Bool?
    let originalStatus: WatchOriginalStatusDTO?
}

struct WatchQualityDTO: Decodable {
    let quality: Int
    let videoPath: String
    let isDefault: Int
    let isEntry: Int
    let isVipEquity: Int
}

struct WatchOriginalStatusDTO: Decodable {
    let isCharge: Int?
}
