import Foundation
import Combine

protocol DramaBoxRepositoryProtocol {
    func getRecommended(page: Int, lang: String) -> AnyPublisher<[DramaBoxItem], APIError>
    func getNewRelease(page: Int, lang: String, pageSize: Int) -> AnyPublisher<[DramaBoxItem], APIError>
    func search(query: String, page: Int, lang: String) -> AnyPublisher<[DramaBoxItem], APIError>
    func getChapters(bookId: String, lang: String) -> AnyPublisher<[Chapter], APIError>
    func getPlayer(bookId: String, chapterIndex: Int, lang: String) -> AnyPublisher<EpisodePlayer, APIError>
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

    func getChapters(bookId: String, lang: String) -> AnyPublisher<[Chapter], APIError> {
        remoteDataSource.fetchChapters(bookId: bookId, lang: lang)
            .tryMap { response -> [Chapter] in
                guard response.success, let data = response.data else {
                    throw APIError.server(statusCode: -1, message: "Invalid response")
                }

                return data.chapterList.map { dto in
                    Chapter(
                        id: dto.chapterId,
                        index: dto.chapterIndex,
                        isCharge: dto.isCharge == 1,
                        isPay: dto.isPay == 1,
                        qualities: dto.chapterSizeVoList.map { size in
                            ChapterQuality(quality: size.quality, size: size.size)
                        }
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

    func getPlayer(bookId: String, chapterIndex: Int, lang: String) -> AnyPublisher<EpisodePlayer, APIError> {
        remoteDataSource.fetchPlayer(bookId: bookId, chapterIndex: chapterIndex, lang: lang)
            .tryMap { response -> EpisodePlayer in
                guard response.success, let data = response.data else {
                    throw APIError.server(statusCode: -1, message: "Invalid response")
                }

                let qualities = data.qualities.map { q in
                    EpisodeQuality(
                        quality: q.quality,
                        videoPath: URL(string: q.videoPath),
                        isDefault: q.isDefault == 1,
                        isVip: q.isVipEquity == 1
                    )
                }

                return EpisodePlayer(
                    bookId: data.bookId,
                    chapterIndex: data.chapterIndex,
                    videoUrl: URL(string: data.videoUrl),
                    coverURL: URL(string: data.cover ?? ""),
                    unlockedNow: data.unlockedNow ?? false,
                    isCharge: data.originalStatus?.isCharge == 1,
                    qualities: qualities
                )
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
