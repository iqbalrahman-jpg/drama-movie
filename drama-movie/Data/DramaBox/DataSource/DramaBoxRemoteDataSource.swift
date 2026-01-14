import Foundation
import Combine

protocol DramaBoxRemoteDataSourceProtocol {
    func fetchRecommended(page: Int, lang: String) -> AnyPublisher<DramaBoxListResponseDTO, APIError>
    func fetchNewRelease(page: Int, lang: String, pageSize: Int) -> AnyPublisher<DramaBoxListResponseDTO, APIError>
    func search(query: String, page: Int, lang: String) -> AnyPublisher<DramaBoxListResponseDTO, APIError>
    func fetchChapters(bookId: String, lang: String) -> AnyPublisher<ChapterListResponseDTO, APIError>
    func fetchPlayer(bookId: String, chapterIndex: Int, lang: String) -> AnyPublisher<WatchResponseDTO, APIError>
}

final class DramaBoxRemoteDataSource: DramaBoxRemoteDataSourceProtocol {
    private let client: APIClientProtocol

    init(client: APIClientProtocol = APIClient()) {
        self.client = client
    }

    func fetchRecommended(page: Int, lang: String) -> AnyPublisher<DramaBoxListResponseDTO, APIError> {
        client.request(DramaBoxAPICall.recommended(page: page, lang: lang))
    }

    func fetchNewRelease(page: Int, lang: String, pageSize: Int) -> AnyPublisher<DramaBoxListResponseDTO, APIError> {
        client.request(DramaBoxAPICall.newRelease(page: page, lang: lang, pageSize: pageSize))
    }

    func search(query: String, page: Int, lang: String) -> AnyPublisher<DramaBoxListResponseDTO, APIError> {
        client.request(DramaBoxAPICall.search(query: query, page: page, lang: lang))
    }

    func fetchChapters(bookId: String, lang: String) -> AnyPublisher<ChapterListResponseDTO, APIError> {
        client.request(DramaBoxAPICall.chapters(bookId: bookId, lang: lang))
    }

    func fetchPlayer(bookId: String, chapterIndex: Int, lang: String) -> AnyPublisher<WatchResponseDTO, APIError> {
        client.request(DramaBoxAPICall.player(bookId: bookId, chapterIndex: chapterIndex, lang: lang))
    }
}
