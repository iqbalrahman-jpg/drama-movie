import Foundation

struct DramaBoxItem: Identifiable {
    let id: String
    let title: String
    let synopsis: String
    let coverURL: URL?
    let playCount: String
    let tags: [String]
    let cornerName: String?
    let cornerColor: String?
    let rankCopy: String?
}
