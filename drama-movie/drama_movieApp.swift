//
//  drama_movieApp.swift
//  drama-movie
//
//  Created by Iqbal Rahman on 2026-01-03.
//

import SwiftUI
import CoreData

@main
struct drama_movieApp: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) var delegate
    @StateObject private var navigator = Navigator()
    let persistenceController = PersistenceController.shared

    var body: some Scene {
        WindowGroup {
            NavigationStack(path: $navigator.path) {
                TabMenuView()
                    .environment(\.managedObjectContext, persistenceController.container.viewContext)
                    .navigationDestination(for: Route.self) { route in
                        switch route {
                        case let .movie(screen):
                            switch screen {
                            case .dramaBox:
                                DramaBoxView()
                                    .navigationBarBackButtonHidden()
                            case .dramaBoxSearch:
                                DramaBoxSearchView()
                                    .navigationBarBackButtonHidden()
                            case let .dramaBoxDetail(bookId, title):
                                DramaBoxDetailView(bookId: bookId, title: title)
                                    .navigationBarBackButtonHidden()
                            case let .dramaBoxPlayer(bookId, chapterIndex, title, totalChapters):
                                EpisodePlayerView(
                                    bookId: bookId,
                                    chapterIndex: chapterIndex,
                                    title: title,
                                    totalChapters: totalChapters
                                )
                                .navigationBarBackButtonHidden()
                            }
                        }
                    }
            }
            .environmentObject(navigator)
        }
    }
}
