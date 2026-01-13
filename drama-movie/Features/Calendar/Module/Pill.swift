//
//  Pill.swift
//  drama-movie
//
//  Created by Iqbal Rahman on 2026-01-13.
//

import SwiftUI

struct Pill: View {
    let text: String
    let icon: String
    let tint: Color

    var body: some View {
        Label(text, systemImage: icon)
            .font(.caption.weight(.semibold))
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(
                Capsule()
                    .fill(tint.opacity(0.15))
            )
            .foregroundStyle(tint)
    }
}
