import SwiftUI
import AVKit

struct EpisodePlayerView: View {
    let bookId: String
    let chapterIndex: Int
    let title: String?
    let totalChapters: Int?

    @StateObject private var viewModel: EpisodePlayerViewModel
    @EnvironmentObject private var navigator: Navigator
    
    @State private var rowMaxWidth: CGFloat = 0
    @State private var showFullscreen = false

    init(bookId: String, chapterIndex: Int, title: String?, totalChapters: Int?) {
        self.bookId = bookId
        self.chapterIndex = chapterIndex
        self.title = title
        self.totalChapters = totalChapters
        _viewModel = StateObject(wrappedValue: EpisodePlayerViewModel(bookId: bookId, chapterIndex: chapterIndex, totalChapters: totalChapters))
    }

    private let gradientColors = [
        Color(red: 0.95, green: 0.97, blue: 1.0),
        Color(red: 0.91, green: 0.95, blue: 0.96),
        Color(red: 0.97, green: 0.93, blue: 0.96)
    ]

    var body: some View {
        ZStack {
            LinearGradient(colors: gradientColors, startPoint: .topLeading, endPoint: .bottomTrailing)
                .ignoresSafeArea()

            VStack(spacing: 16) {
                header

                if viewModel.isLoading {
                    ProgressView("Loading player…")
                        .padding(.top, 20)
                }

                if let error = viewModel.errorMessage {
                    errorView(message: error)
                }

                GeometryReader { geometry in
                    VStack {
                        if let player = viewModel.player {
                            VideoPlayer(player: player)
                                .frame(maxHeight: .infinity)
                                .background(Color.black.opacity(0.8))
                                .cornerRadius(14)
                                .shadow(color: Color.black.opacity(0.15), radius: 20, x: 0, y: 10)
                                .onDisappear {
                                    player.pause()
                                }
                        } else {
                            RoundedRectangle(cornerRadius: 14)
                                .fill(Color.black.opacity(0.1))
                                .frame(maxHeight: .infinity)
                                .overlay(
                                    Text("Select quality to start playback")
                                        .foregroundStyle(Color.black.opacity(0.6))
                                )
                                .padding(.vertical, 4)
                        }
                        qualitySelector
                        fullscreenButton
                        controls
                    }
                }
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 16)
        }
        .fullScreenCover(isPresented: $showFullscreen) {
            if let player = viewModel.player {
                ZStack(alignment: .topTrailing) {
                    FullscreenPlayerView(player: player)
                        .ignoresSafeArea()
                }
            } else {
                Text("No video available")
            }
        }
    }
}

private extension EpisodePlayerView {
    var header: some View {
        HStack {
            Button {
                navigator.pop()
            } label: {
                HStack(spacing: 6) {
                    Image(systemName: "chevron.left")
                    Text("Back")
                }
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(Color.black.opacity(0.75))
                .padding(.horizontal, 10)
                .padding(.vertical, 6)
                .background(
                    Capsule().fill(Color.white.opacity(0.9))
                )
                .shadow(color: Color.black.opacity(0.08), radius: 10, x: 0, y: 6)
            }

            VStack(alignment: .leading, spacing: 4) {
                Text(title ?? "Episode \(viewModel.currentChapterIndex + 1)")
                    .font(.headline)
                    .foregroundStyle(Color.black.opacity(0.9))
                    .frame(maxWidth: .infinity, alignment: .leading)
                Text("Episode \(viewModel.currentChapterIndex + 1)")
                    .font(.caption)
                    .foregroundStyle(Color.black.opacity(0.6))
            }
        }
    }

    var qualitySelector: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Resolution")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(Color.black.opacity(0.75))

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(viewModel.qualities) { quality in
                        Button {
                            viewModel.selectQuality(quality)
                        } label: {
                            HStack(spacing: 6) {
                                Text("\(quality.quality)p")
                                    .foregroundStyle(Color.black)
                                    .font(.subheadline.weight(.semibold))
                                if quality.isVip {
                                    Text("VIP")
                                        .font(.caption.weight(.semibold))
                                        .padding(.horizontal, 6)
                                        .padding(.vertical, 2)
                                        .background(
                                            Capsule().fill(Color.yellow.opacity(0.2))
                                        )
                                }
                            }
                            .padding(.horizontal, 12)
                            .padding(.vertical, 8)
                            .background(
                                RoundedRectangle(cornerRadius: 12)
                                    .fill(quality.id == viewModel.selectedQuality?.id ? Color.blue.opacity(0.15) : Color.white.opacity(0.95))
                            )
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(Color.black.opacity(0.05))
                            )
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    var controls: some View {
        HStack(spacing: 12) {
            Button {
                viewModel.goPrevious()
            } label: {
                HStack {
                    Image(systemName: "chevron.left")
                    Text("Previous")
                        .foregroundStyle(Color.black)
                }
            }
            .disabled(!viewModel.canGoPrevious)
            .buttonStyle(.bordered)
            
            Spacer()

            Button {
                viewModel.goNext()
            } label: {
                HStack {
                    Text("Next")
                        .foregroundStyle(Color.black)
                    Image(systemName: "chevron.right")
                }
            }
            .disabled(!viewModel.canGoNext)
            .buttonStyle(.bordered)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    func errorView(message: String) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Failed to load player")
                .font(.subheadline.bold())
                .foregroundStyle(Color.red.opacity(0.9))
            Text(message)
                .font(.footnote)
                .foregroundStyle(Color.black.opacity(0.7))
            Button("Retry") {
                viewModel.loadPlayer()
            }
            .font(.footnote.bold())
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(Color.white.opacity(0.95))
        )
        .shadow(color: Color.black.opacity(0.06), radius: 12, x: 0, y: 8)
    }

    var fullscreenButton: some View {
        HStack {
            Button {
                showFullscreen = true
            } label: {
                HStack(spacing: 6) {
                    Image(systemName: "arrow.up.left.and.arrow.down.right")
                    Text("Fullscreen")
                }
            }
            .buttonStyle(.bordered)
            Spacer()
        }
    }
}

struct FullscreenPlayerView: UIViewControllerRepresentable {
    let player: AVPlayer

    func makeUIViewController(context: Context) -> AVPlayerViewController {
        let controller = AVPlayerViewController()
        controller.player = player
        controller.entersFullScreenWhenPlaybackBegins = true
        controller.exitsFullScreenWhenPlaybackEnds = true
        controller.modalPresentationStyle = .fullScreen
        return controller
    }

    func updateUIViewController(_ uiViewController: AVPlayerViewController, context: Context) {
        uiViewController.player = player
    }
}
