import SwiftUI

struct DramaBoxDetailView: View {
    let bookId: String
    let title: String?

    @StateObject private var viewModel = DramaBoxDetailViewModel()
    @EnvironmentObject private var navigator: Navigator
    @State private var showingPlayer = false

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
                    ProgressView("Loading chapters…")
                        .padding(.top, 20)
                }

                if let error = viewModel.errorMessage {
                    errorView(message: error)
                }

                ScrollView {
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 12), count: 5), spacing: 12) {
                        ForEach(viewModel.chapters) { chapter in
                            Button {
                                navigator.push(.movie(.dramaBoxPlayer(bookId: bookId, chapterIndex: chapter.index, title: title, totalChapters: viewModel.chapters.count)))
                            } label: {
                                chapterTile(chapter: chapter)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.vertical, 12)
                }
            }
            .padding(.top, 12)
        }
        .onAppear {
            viewModel.load(bookId: bookId)
        }
    }
}

private extension DramaBoxDetailView {
    var header: some View {
        VStack(alignment: .leading, spacing: 8) {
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

                Spacer()
            }

            Text(title ?? "Detail")
                .font(.title2.bold())
                .foregroundStyle(Color.black.opacity(0.9))

            Text("All available chapters and download sizes.")
                .font(.callout)
                .foregroundStyle(Color.black.opacity(0.65))
        }
        .padding(.horizontal, 20)
    }

    func chapterTile(chapter: Chapter) -> some View {
        VStack(spacing: 6) {
            Text("\(chapter.index + 1)")
                .font(.headline)
                .foregroundStyle(Color.black.opacity(0.9))
                .frame(maxWidth: .infinity, alignment: .center)
        }
        .frame(maxWidth: .infinity, minHeight: 70)
        .padding(8)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.white.opacity(0.94))
        )
        .shadow(color: Color.black.opacity(0.08), radius: 10, x: 0, y: 8)
    }

    func errorView(message: String) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Failed to load chapters")
                .font(.subheadline.bold())
                .foregroundStyle(Color.red.opacity(0.9))
            Text(message)
                .font(.footnote)
                .foregroundStyle(Color.black.opacity(0.7))
            Button("Retry") {
                viewModel.load(bookId: bookId)
            }
            .font(.footnote.bold())
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(Color.white.opacity(0.95))
        )
        .shadow(color: Color.black.opacity(0.06), radius: 12, x: 0, y: 8)
        .padding(.horizontal, 20)
    }
}
