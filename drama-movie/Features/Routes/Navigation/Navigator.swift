//
//  Navigator.swift
//  drama-movie
//
//  Created by Iqbal Rahman on 2026-01-03.
//

import Foundation
import SwiftUI
import Combine

final class Navigator: ObservableObject {
    @Published var path = NavigationPath()

    func push(_ route: Route) {
        path.append(route)
    }

    func pop() {
        guard !path.isEmpty else { return }
        path.removeLast()
    }

    func popToRoot() {
        path = NavigationPath()
    }
}
