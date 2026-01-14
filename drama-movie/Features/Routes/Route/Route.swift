//
//  Route.swift
//  drama-movie
//
//  Created by Iqbal Rahman on 2026-01-03.
//

enum Route: Hashable {
    case movie(MovieRoute)
}

enum MovieRoute: Hashable {
    case dramaBox
    case dramaBoxSearch
    case dramaBoxDetail(bookId: String, title: String?)
    case dramaBoxPlayer(bookId: String, chapterIndex: Int, title: String?, totalChapters: Int?)
}

//enum HomeRoute: Hashable {
//    case dashboard
//    case profile
//}
//
//enum ListRoute: Hashable {
//    case list
//    case detail(id: Int)
//}
//
//enum SettingsRoute: Hashable {
//    case main
//    case about
//}
