import Foundation
import Combine

protocol DramaBoxRepositoryProtocol {
    func getRecommended(page: Int, lang: String) -> AnyPublisher<[DramaBoxItem], APIError>
    func getNewRelease(page: Int, lang: String, pageSize: Int) -> AnyPublisher<[DramaBoxItem], APIError>
    func search(query: String, page: Int, lang: String) -> AnyPublisher<[DramaBoxItem], APIError>
}

final class DramaBoxRepository: DramaBoxRepositoryProtocol {
    private let remoteDataSource: DramaBoxRemoteDataSourceProtocol

    init(remoteDataSource: DramaBoxRemoteDataSourceProtocol = DramaBoxRemoteDataSource()) {
        self.remoteDataSource = remoteDataSource
    }

    func getRecommended(page: Int, lang: String) -> AnyPublisher<[DramaBoxItem], APIError> {
        remoteDataSource.fetchRecommended(page: page, lang: lang)
            .tryMap { response -> [DramaBoxItem] in
                guard response.success, let data = response.data else {
                    throw APIError.server(statusCode: -1, message: "Invalid response")
                }

                return data.list.map { dto in
                    DramaBoxItem(
                        id: dto.bookId,
                        title: dto.bookName,
                        synopsis: dto.introduction ?? "",
                        coverURL: URL(string: dto.cover),
                        playCount: dto.playCount ?? "-",
                        tags: dto.tags ?? dto.tagNames ?? [],
                        cornerName: dto.corner?.name,
                        cornerColor: dto.corner?.color,
                        rankCopy: dto.rank?.recCopy
                    )
                }
            }
            .mapError { error in
                if let apiError = error as? APIError {
                    return apiError
                }
                return .unknown
            }
            .eraseToAnyPublisher()
    }

    func getNewRelease(page: Int, lang: String, pageSize: Int) -> AnyPublisher<[DramaBoxItem], APIError> {
        remoteDataSource.fetchNewRelease(page: page, lang: lang, pageSize: pageSize)
            .tryMap { response -> [DramaBoxItem] in
                guard response.success, let data = response.data else {
                    throw APIError.server(statusCode: -1, message: "Invalid response")
                }

                return data.list.map { dto in
                    DramaBoxItem(
                        id: dto.bookId,
                        title: dto.bookName,
                        synopsis: dto.introduction ?? "",
                        coverURL: URL(string: dto.cover),
                        playCount: dto.playCount ?? "-",
                        tags: dto.tags ?? dto.tagNames ?? [],
                        cornerName: dto.corner?.name,
                        cornerColor: dto.corner?.color,
                        rankCopy: dto.rank?.recCopy
                    )
                }
            }
            .mapError { error in
                if let apiError = error as? APIError {
                    return apiError
                }
                return .unknown
            }
            .eraseToAnyPublisher()
    }

    func search(query: String, page: Int, lang: String) -> AnyPublisher<[DramaBoxItem], APIError> {
        remoteDataSource.search(query: query, page: page, lang: lang)
            .tryMap { response -> [DramaBoxItem] in
                guard response.success, let data = response.data else {
                    throw APIError.server(statusCode: -1, message: "Invalid response")
                }

                return data.list.map { dto in
                    DramaBoxItem(
                        id: dto.bookId,
                        title: dto.bookName,
                        synopsis: dto.introduction ?? "",
                        coverURL: URL(string: dto.cover),
                        playCount: dto.playCount ?? "-",
                        tags: dto.tags ?? dto.tagNames ?? [],
                        cornerName: dto.corner?.name,
                        cornerColor: dto.corner?.color,
                        rankCopy: dto.rank?.recCopy
                    )
                }
            }
            .mapError { error in
                if let apiError = error as? APIError {
                    return apiError
                }
                return .unknown
            }
            .eraseToAnyPublisher()
    }
}
