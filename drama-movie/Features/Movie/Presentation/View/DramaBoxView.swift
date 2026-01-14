//
//  DramaBoxView.swift
//  drama-movie
//
//  Created by Iqbal Rahman on 2026-01-03.
//

import SwiftUI

struct DramaBoxView: View {
    @StateObject private var viewModel = DramaBoxViewModel()
    @Environment(\.colorScheme) private var colorScheme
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

            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 20) {
                    header
                    searchSection
                    recommendedSection
                    newReleaseSection
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 24)
            }
        }
        .onAppear {
            viewModel.loadRecommended()
            viewModel.loadNewReleases()
        }
    }
}

private extension DramaBoxView {
    var header: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 12) {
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
                        Capsule()
                            .fill(Color.white.opacity(0.9))
                    )
                    .shadow(color: Color.black.opacity(0.08), radius: 10, x: 0, y: 6)
                }

                Spacer()
            }

            Text("DramaBox")
                .font(.largeTitle.bold())
                .foregroundStyle(Color.black.opacity(0.9))

            Text("Discover your next binge with personalized picks.")
                .font(.callout)
                .foregroundStyle(Color.black.opacity(0.65))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    var searchSection: some View {
        Button {
            navigator.push(.movie(.dramaBoxSearch))
        } label: {
            HStack(spacing: 10) {
                Image(systemName: "magnifyingglass")
                    .foregroundStyle(Color.black.opacity(0.5))
                Text("Search movie")
                    .foregroundStyle(Color.black.opacity(0.6))
                    .frame(maxWidth: .infinity, alignment: .leading)
                Image(systemName: "chevron.right")
                    .foregroundStyle(Color.black.opacity(0.35))
            }
            .padding()
            .background(
                RoundedRectangle(cornerRadius: 14)
                    .fill(Color.white.opacity(0.95))
            )
            .shadow(color: Color.black.opacity(0.08), radius: 12, x: 0, y: 8)
        }
    }

    var recommendedSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Recommended for you")
                    .font(.title3.bold())
                    .foregroundStyle(Color.black.opacity(0.85))
                Spacer()
                if viewModel.isLoading {
                    ProgressView()
                        .progressViewStyle(.circular)
                }
            }

            if let error = viewModel.errorMessage {
                errorView(message: error)
            } else if viewModel.recommended.isEmpty && viewModel.isLoading {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 12) {
                        ForEach(0..<3, id: \.self) { _ in
                            RoundedRectangle(cornerRadius: 18)
                                .fill(Color.white.opacity(0.6))
                                .frame(width: 260, height: 150)
                                .shimmer()
                        }
                    }
                }
            } else {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 12) {
                        ForEach(viewModel.recommended) { item in
                            Button {
                                navigator.push(.movie(.dramaBoxDetail(bookId: item.id, title: item.title)))
                            } label: {
                                recommendedCard(item: item)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
            }
        }
    }

    func newReleaseCard(item: DramaBoxItem) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            ZStack(alignment: .topLeading) {
                AsyncImage(url: item.coverURL) { phase in
                    switch phase {
                    case .success(let image):
                        image
                            .resizable()
                            .scaledToFill()
                    default:
                        Rectangle()
                            .fill(Color.gray.opacity(0.2))
                    }
                }
                .frame(width: 160, height: 200)
                .clipShape(RoundedRectangle(cornerRadius: 14))

                if let corner = item.cornerName {
                    Text(corner)
                        .font(.caption2.weight(.semibold))
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(
                            Capsule().fill(Color(hex: item.cornerColor ?? "#4D65ED").opacity(0.85))
                        )
                        .foregroundStyle(Color.white)
                        .padding(8)
                }
            }

            VStack(alignment: .leading, spacing: 6) {
                Text(item.title)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Color.black.opacity(0.9))
                    .lineLimit(2)

                Label(item.playCount, systemImage: "play.circle.fill")
                    .font(.caption)
                    .foregroundStyle(Color.black.opacity(0.65))
            }
        }
        .frame(width: 160)
        .frame(minHeight: 250)
        .padding(10)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.white.opacity(0.94))
        )
        .shadow(color: Color.black.opacity(0.08), radius: 14, x: 0, y: 10)
    }

    var newReleaseSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("New releases")
                    .font(.title3.bold())
                    .foregroundStyle(Color.black.opacity(0.85))
                Spacer()
                if viewModel.isLoadingNew {
                    ProgressView()
                        .progressViewStyle(.circular)
                }
            }

            if let error = viewModel.newErrorMessage {
                errorView(message: error, retry: {
                    viewModel.loadNewReleases()
                })
            } else if viewModel.newReleases.isEmpty && viewModel.isLoadingNew {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 12) {
                        ForEach(0..<4, id: \.self) { _ in
                            RoundedRectangle(cornerRadius: 14)
                                .fill(Color.white.opacity(0.6))
                                .frame(width: 160, height: 240)
                                .shimmer()
                        }
                    }
                }
            } else {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 12) {
                        ForEach(viewModel.newReleases) { item in
                            Button {
                                navigator.push(.movie(.dramaBoxDetail(bookId: item.id, title: item.title)))
                            } label: {
                                newReleaseCard(item: item)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
            }
        }
    }

    func recommendedCard(item: DramaBoxItem) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .top, spacing: 12) {
                AsyncImage(url: item.coverURL) { phase in
                    switch phase {
                    case .success(let image):
                        image
                            .resizable()
                            .scaledToFill()
                    default:
                        Rectangle()
                            .fill(Color.gray.opacity(0.2))
                            .overlay {
                                Image(systemName: "book.closed.fill")
                                    .foregroundStyle(Color.gray.opacity(0.6))
                            }
                    }
                }
                .frame(width: 90, height: 120)
                .clipShape(RoundedRectangle(cornerRadius: 12))

                VStack(alignment: .leading, spacing: 8) {
                    HStack(spacing: 6) {
                        if let corner = item.cornerName {
                            Text(corner)
                                .font(.caption.weight(.semibold))
                                .padding(.horizontal, 8)
                                .padding(.vertical, 4)
                                .background(
                                    Capsule().fill(Color(hex: item.cornerColor ?? "#4D65ED").opacity(0.15))
                                )
                        }

                        if let rank = item.rankCopy {
                            Text(rank)
                                .font(.caption2.weight(.semibold))
                                .foregroundStyle(Color.black.opacity(0.6))
                        }
                    }

                    Text(item.title)
                        .font(.headline)
                        .foregroundStyle(Color.black.opacity(0.9))
                        .lineLimit(2)

                    Text(item.synopsis)
                        .font(.footnote)
                        .foregroundStyle(Color.black.opacity(0.7))
                        .lineLimit(3)

                    Label(item.playCount, systemImage: "play.circle")
                        .font(.caption)
                        .foregroundStyle(Color.black.opacity(0.6))
                }
            }

            if !item.tags.isEmpty {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 6) {
                        ForEach(item.tags.prefix(4), id: \.self) { tag in
                            Text(tag)
                                .foregroundStyle(Color.black.opacity(0.7))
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
        .frame(width: 260)
        .frame(minHeight: 170)
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 18)
                .fill(Color.white.opacity(0.94))
        )
        .shadow(color: Color.black.opacity(0.08), radius: 18, x: 0, y: 12)
    }

    var skeletonList: some View {
        VStack(spacing: 12) {
            ForEach(0..<3, id: \.self) { _ in
                RoundedRectangle(cornerRadius: 18)
                    .fill(Color.white.opacity(0.6))
                    .frame(height: 140)
                    .shimmer()
            }
        }
    }

    func errorView(message: String) -> some View {
        errorView(message: message) {
            viewModel.loadRecommended()
        }
    }

    func errorView(message: String, retry: @escaping () -> Void) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Failed to load recommendations")
                .font(.subheadline.bold())
                .foregroundStyle(Color.red.opacity(0.9))
            Text(message)
                .font(.footnote)
                .foregroundStyle(Color.black.opacity(0.7))
            Button("Retry") {
                retry()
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
}
