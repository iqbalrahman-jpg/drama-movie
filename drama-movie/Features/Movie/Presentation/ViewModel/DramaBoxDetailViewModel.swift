import Foundation
import Combine

final class DramaBoxDetailViewModel: ObservableObject {
    @Published var chapters: [Chapter] = []
    @Published var isLoading = false
    @Published var errorMessage: String?

    private let useCase: DramaBoxUseCaseProtocol
    private var cancellables = Set<AnyCancellable>()

    init(useCase: DramaBoxUseCaseProtocol = DramaBoxUseCase()) {
        self.useCase = useCase
    }

    func load(bookId: String, lang: String = "in") {
        isLoading = true
        errorMessage = nil

        useCase.getChapters(bookId: bookId, lang: lang)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                guard let self else { return }
                self.isLoading = false
                if case let .failure(error) = completion {
                    self.errorMessage = error.errorDescription
                }
            } receiveValue: { [weak self] chapters in
                self?.chapters = chapters.sorted(by: { $0.index < $1.index })
            }
            .store(in: &cancellables)
    }
}
