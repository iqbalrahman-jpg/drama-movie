import Foundation

struct DramaBoxListResponseDTO: Decodable {
    let success: Bool
    let data: DramaBoxListDataDTO?
}

struct DramaBoxListDataDTO: Decodable {
    let list: [DramaBoxItemDTO]
    let isMore: Bool?
    let total: Int?
}

struct DramaBoxItemDTO: Decodable {
    let bookId: String
    let bookName: String
    let introduction: String?
    let cover: String
    let chapterCount: Int?
    let playCount: String?
    let corner: CornerDTO?
    let tags: [String]?
    let tagNames: [String]?
    let tagV3s: [TagDTO]?
    let rank: RankDTO?
}

struct CornerDTO: Decodable {
    let cornerType: Int?
    let name: String?
    let color: String?
}

struct TagDTO: Decodable {
    let tagId: Int
    let tagName: String
    let tagEnName: String?
}

struct RankDTO: Decodable {
    let rankType: Int?
    let hotCode: String?
    let recCopy: String?
    let sort: Int?
}
