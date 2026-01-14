import Foundation
import Combine

final class DramaBoxSearchViewModel: ObservableObject {
    @Published var query: String = ""
    @Published var results: [DramaBoxItem] = []
    @Published var isLoading = false
    @Published var isLoadingPage = false
    @Published var errorMessage: String?

    private let useCase: DramaBoxUseCaseProtocol
    private var cancellables = Set<AnyCancellable>()
    private let pageSize = 10
    private var currentPage = 1
    private var hasMore = true
    private var activeQuery: String = ""

    init(useCase: DramaBoxUseCaseProtocol = DramaBoxUseCase()) {
        self.useCase = useCase
        bindSearch()
    }

    private func bindSearch() {
        $query
            .debounce(for: .milliseconds(400), scheduler: RunLoop.main)
            .removeDuplicates()
            .sink { [weak self] text in
                self?.performSearch(text: text)
            }
            .store(in: &cancellables)
    }

    private func performSearch(text: String) {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard trimmed.count >= 3 else {
            results = []
            errorMessage = nil
            isLoading = false
            isLoadingPage = false
            hasMore = true
            activeQuery = ""
            return
        }

        activeQuery = trimmed
        isLoading = true
        isLoadingPage = true
        errorMessage = nil
        currentPage = 1
        hasMore = true

        fetch(query: trimmed, page: currentPage, append: false)
    }

    private func fetch(query: String, page: Int, append: Bool) {
        useCase.search(query: query, page: page, lang: "in")
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                guard let self else { return }
                if !append {
                    self.isLoading = false
                }
                self.isLoadingPage = false
                if case let .failure(error) = completion {
                    self.errorMessage = error.errorDescription
                }
            } receiveValue: { [weak self] items in
                guard let self else { return }
                if append {
                    self.results.append(contentsOf: items)
                } else {
                    self.results = items
                }
                self.hasMore = items.count >= self.pageSize
            }
            .store(in: &cancellables)
    }

    func loadNextPageIfNeeded(currentItem: DramaBoxItem) {
        guard hasMore,
              !isLoadingPage,
              !activeQuery.isEmpty,
              let last = results.last,
              last.id == currentItem.id else { return }

        currentPage += 1
        isLoadingPage = true
        fetch(query: activeQuery, page: currentPage, append: true)
    }
}
