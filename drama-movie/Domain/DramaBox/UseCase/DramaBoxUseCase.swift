import Foundation
import Combine

protocol DramaBoxUseCaseProtocol {
    func getRecommended(page: Int, lang: String) -> AnyPublisher<[DramaBoxItem], APIError>
    func getNewRelease(page: Int, lang: String, pageSize: Int) -> AnyPublisher<[DramaBoxItem], APIError>
    func search(query: String, page: Int, lang: String) -> AnyPublisher<[DramaBoxItem], APIError>
    func getChapters(bookId: String, lang: String) -> AnyPublisher<[Chapter], APIError>
    func getPlayer(bookId: String, chapterIndex: Int, lang: String) -> AnyPublisher<EpisodePlayer, APIError>
}

final class DramaBoxUseCase: DramaBoxUseCaseProtocol {
    private let repository: DramaBoxRepositoryProtocol

    init(repository: DramaBoxRepositoryProtocol = DramaBoxRepository()) {
        self.repository = repository
    }

    func getRecommended(page: Int, lang: String) -> AnyPublisher<[DramaBoxItem], APIError> {
        repository.getRecommended(page: page, lang: lang)
    }

    func getNewRelease(page: Int, lang: String, pageSize: Int) -> AnyPublisher<[DramaBoxItem], APIError> {
        repository.getNewRelease(page: page, lang: lang, pageSize: pageSize)
    }

    func search(query: String, page: Int, lang: String) -> AnyPublisher<[DramaBoxItem], APIError> {
        repository.search(query: query, page: page, lang: lang)
    }

    func getChapters(bookId: String, lang: String) -> AnyPublisher<[Chapter], APIError> {
        repository.getChapters(bookId: bookId, lang: lang)
    }

    func getPlayer(bookId: String, chapterIndex: Int, lang: String) -> AnyPublisher<EpisodePlayer, APIError> {
        repository.getPlayer(bookId: bookId, chapterIndex: chapterIndex, lang: lang)
    }
}
