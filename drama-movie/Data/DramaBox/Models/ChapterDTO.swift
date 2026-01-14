import Foundation

struct ChapterListResponseDTO: Decodable {
    let success: Bool
    let data: ChapterDataDTO?
}

struct ChapterDataDTO: Decodable {
    let chapterList: [ChapterDTO]
}

struct ChapterDTO: Decodable {
    let chapterId: String
    let chapterIndex: Int
    let isCharge: Int
    let isPay: Int
    let chapterSizeVoList: [ChapterQualityDTO]
}

struct ChapterQualityDTO: Decodable {
    let quality: Int
    let size: Int
}
