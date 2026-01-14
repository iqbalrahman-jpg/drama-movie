import SwiftUI

struct DramaBoxSearchView: View {
    @StateObject private var viewModel = DramaBoxSearchViewModel()
    @EnvironmentObject private var navigator: Navigator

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
                searchBar

                if viewModel.isLoading {
                    ProgressView("Searching…")
                        .padding(.top, 20)
                }

                if let error = viewModel.errorMessage {
                    errorView(message: error)
                }

                ScrollView(showsIndicators: false) {
                    LazyVStack(spacing: 12) {
                        ForEach(viewModel.results) { item in
                            Button {
                                navigator.push(.movie(.dramaBoxDetail(bookId: item.id, title: item.title)))
                            } label: {
                                resultRow(item: item)
                            }
                            .buttonStyle(.plain)
                            .onAppear {
                                viewModel.loadNextPageIfNeeded(currentItem: item)
                            }
                        }

                        if viewModel.isLoadingPage && viewModel.results.count >= 1 {
                            HStack {
                                Spacer()
                                ProgressView()
                                Spacer()
                            }
                            .padding(.vertical, 12)
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.vertical, 12)
                }
            }
            .padding(.top, 12)
        }
    }
}

private extension DramaBoxSearchView {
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

            Spacer()

            Text("Search")
                .font(.title2.bold())
                .foregroundStyle(Color.black.opacity(0.9))

            Spacer()

            Spacer()
                .frame(width: 60)
        }
        .padding(.horizontal, 20)
    }

    var searchBar: some View {
        HStack(spacing: 10) {
            Image(systemName: "magnifyingglass")
                .foregroundStyle(Color.black.opacity(0.5))
            TextField("Search Dramabox (min 3 letters)", text: $viewModel.query)
                .foregroundStyle(Color.black.opacity(0.6))
                .textInputAutocapitalization(.none)
                .disableAutocorrection(true)

            if !viewModel.query.isEmpty {
                Button {
                    viewModel.query = ""
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundStyle(Color.black.opacity(0.35))
                }
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(Color.white.opacity(0.95))
        )
        .padding(.horizontal, 20)
    }

    func resultRow(item: DramaBoxItem) -> some View {
        HStack(alignment: .top, spacing: 12) {
            AsyncImage(url: item.coverURL) { phase in
                switch phase {
                case .success(let image):
                    image.resizable().scaledToFill()
                default:
                    Rectangle()
                        .fill(Color.gray.opacity(0.2))
                        .overlay {
                            Image(systemName: "book.fill")
                                .foregroundStyle(Color.gray.opacity(0.6))
                        }
                }
            }
            .frame(width: 90, height: 120)
            .clipShape(RoundedRectangle(cornerRadius: 12))

            VStack(alignment: .leading, spacing: 8) {
                Text(item.title)
                    .font(.headline)
                    .foregroundStyle(Color.black.opacity(0.9))
                    .lineLimit(2)

                Label(item.playCount, systemImage: "play.circle.fill")
                    .font(.caption)
                    .foregroundStyle(Color.black.opacity(0.6))

                if !item.tags.isEmpty {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 6) {
                            ForEach(item.tags.prefix(4), id: \.self) { tag in
                                Text(tag)
                                    .foregroundStyle(Color.black.opacity(0.6))
                                    .font(.caption2.weight(.semibold))
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 4)
                                    .background(
                                        Capsule().fill(Color.white.opacity(0.9))
                                    )
                                    .overlay(
                                        Capsule().stroke(Color.black.opacity(0.05))
                                    )
                            }
                        }
                    }
                }
            }
            Spacer()
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.white.opacity(0.94))
        )
        .shadow(color: Color.black.opacity(0.08), radius: 14, x: 0, y: 10)
    }

    func errorView(message: String) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Search failed")
                .font(.subheadline.bold())
                .foregroundStyle(Color.red.opacity(0.9))
            Text(message)
                .font(.footnote)
                .foregroundStyle(Color.black.opacity(0.7))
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
