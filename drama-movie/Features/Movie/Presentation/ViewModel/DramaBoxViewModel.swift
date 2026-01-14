import Foundation
import Combine

final class DramaBoxViewModel: ObservableObject {
    @Published var recommended: [DramaBoxItem] = []
    @Published var newReleases: [DramaBoxItem] = []
    @Published var isLoading = false
    @Published var isLoadingNew = false
    @Published var errorMessage: String?
    @Published var newErrorMessage: String?

    private let useCase: DramaBoxUseCaseProtocol
    private var cancellables = Set<AnyCancellable>()

    init(useCase: DramaBoxUseCaseProtocol = DramaBoxUseCase()) {
        self.useCase = useCase
    }

    func loadRecommended(page: Int = 1, lang: String = "in") {
        isLoading = true
        errorMessage = nil

        useCase.getRecommended(page: page, lang: lang)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                guard let self else { return }
                self.isLoading = false
                if case let .failure(error) = completion {
                    self.errorMessage = error.errorDescription
                }
            } receiveValue: { [weak self] items in
                self?.recommended = items
            }
            .store(in: &cancellables)
    }

    func loadNewReleases(page: Int = 1, lang: String = "in", pageSize: Int = 10) {
        isLoadingNew = true
        newErrorMessage = nil

        useCase.getNewRelease(page: page, lang: lang, pageSize: pageSize)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                guard let self else { return }
                self.isLoadingNew = false
                if case let .failure(error) = completion {
                    self.newErrorMessage = error.errorDescription
                }
            } receiveValue: { [weak self] items in
                self?.newReleases = items
            }
            .store(in: &cancellables)
    }
}
