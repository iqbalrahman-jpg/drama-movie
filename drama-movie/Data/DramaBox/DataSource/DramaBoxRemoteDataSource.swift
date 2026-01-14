import Foundation
import Combine

protocol DramaBoxRemoteDataSourceProtocol {
    func fetchRecommended(page: Int, lang: String) -> AnyPublisher<DramaBoxListResponseDTO, APIError>
    func fetchNewRelease(page: Int, lang: String, pageSize: Int) -> AnyPublisher<DramaBoxListResponseDTO, APIError>
    func search(query: String, page: Int, lang: String) -> AnyPublisher<DramaBoxListResponseDTO, APIError>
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
}
