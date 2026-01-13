//
//  TabMenuView.swift
//  drama-movie
//
//  Created by Iqbal Rahman on 2026-01-03.
//

import SwiftUI

struct TabMenuView: View {
    var body: some View {
        TabView {
            DashboardView()
                .tabItem {
                    Label("Dashboard", systemImage: "house")
                }
            
            MovieView()
                .tabItem {
                    Label("Movies", systemImage: "film")
                }

            CalendarLabView()
                .tabItem {
                    Label("Calendar", systemImage: "calendar")
                }
        }
    }
}

#Preview {
    TabMenuView()
}
