import Foundation
import Combine
import AVFoundation

final class EpisodePlayerViewModel: ObservableObject {
    @Published var player: AVPlayer?
    @Published var qualities: [EpisodeQuality] = []
    @Published var selectedQuality: EpisodeQuality?
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var currentChapterIndex: Int

    let bookId: String
    let totalChapters: Int?
    private let useCase: DramaBoxUseCaseProtocol
    private var cancellables = Set<AnyCancellable>()

    init(bookId: String, chapterIndex: Int, totalChapters: Int?, useCase: DramaBoxUseCaseProtocol = DramaBoxUseCase()) {
        self.bookId = bookId
        self.currentChapterIndex = chapterIndex
        self.totalChapters = totalChapters
        self.useCase = useCase
        loadPlayer()
    }

    var canGoPrevious: Bool {
        currentChapterIndex > 0
    }

    var canGoNext: Bool {
        if let total = totalChapters {
            return currentChapterIndex < total - 1
        }
        return true
    }

    func loadPlayer() {
        isLoading = true
        errorMessage = nil

        useCase.getPlayer(bookId: bookId, chapterIndex: currentChapterIndex, lang: "in")
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                guard let self else { return }
                self.isLoading = false
                if case let .failure(error) = completion {
                    self.errorMessage = error.errorDescription
                }
            } receiveValue: { [weak self] player in
                guard let self else { return }
                self.qualities = player.qualities
                if let defaultQuality = player.qualities.first(where: { $0.isDefault }) ?? player.qualities.first {
                    self.selectQuality(defaultQuality)
                } else if let url = player.videoUrl {
                    self.player = AVPlayer(url: url)
                }
            }
            .store(in: &cancellables)
    }

    func selectQuality(_ quality: EpisodeQuality) {
        selectedQuality = quality
        if let url = quality.videoPath {
            player = AVPlayer(url: url)
        }
    }

    func goPrevious() {
        guard canGoPrevious else { return }
        currentChapterIndex -= 1
        loadPlayer()
    }

    func goNext() {
        guard canGoNext else { return }
        currentChapterIndex += 1
        loadPlayer()
    }
}
