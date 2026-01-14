//
//  DashboardView.swift
//  drama-movie
//
//  Created by Iqbal Rahman on 2026-01-03.
//

import SwiftUI

struct MovieView: View {
    @EnvironmentObject var navigator: Navigator
    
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
                VStack(alignment: .leading, spacing: 18) {
                    header
                    
                    VStack(spacing: 12) {
                        cardItem(
                            title: "Dramabox",
                            subtitle: "Premium drama picks and trending series",
                            icon: "play.rectangle.on.rectangle",
                            tint: Color.blue
                        ) {
                            navigator.push(.movie(.dramaBox))
                        }
                        
                        cardItem(
                            title: "ShortMax",
                            subtitle: "Quick binge-worthy shorts",
                            icon: "sparkles.tv",
                            tint: Color.purple
                        ) { }
                        
                        cardItem(
                            title: "DramaWave",
                            subtitle: "Global dramas with live chatter",
                            icon: "waveform",
                            tint: Color.orange
                        ) { }
                    }
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 24)
            }
        }
    }
}

extension MovieView {
    private var header: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Movie Platforms")
                .font(.largeTitle.bold())
                .foregroundStyle(Color.black.opacity(0.9))
            
            Text("Jump into a platform to browse its catalog and favorites.")
                .font(.callout)
                .foregroundStyle(Color.black.opacity(0.65))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
    
    private func cardItem(
        title: String,
        subtitle: String,
        icon: String,
        tint: Color,
        action: @escaping () -> Void
    ) -> some View {
        Button {
            action()
        } label: {
            VStack(alignment: .leading, spacing: 10) {
                HStack(spacing: 12) {
                    Image(systemName: icon)
                        .foregroundStyle(Color.white)
                        .padding(10)
                        .background(Circle().fill(tint.opacity(0.9)))
                    
                    VStack(alignment: .leading, spacing: 4) {
                        Text(title)
                            .font(.headline)
                            .foregroundStyle(Color.black.opacity(0.9))
                        Text(subtitle)
                            .font(.subheadline)
                            .foregroundStyle(Color.black.opacity(0.65))
                    }
                    .multilineTextAlignment(.leading)
                    Spacer()
                    Image(systemName: "chevron.right")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(Color.black.opacity(0.4))
                }
            }
            .padding()
            .background(
                RoundedRectangle(cornerRadius: 18)
                    .fill(Color.white.opacity(0.92))
            )
            .shadow(color: Color.black.opacity(0.08), radius: 18, x: 0, y: 12)
        }
    }
}
