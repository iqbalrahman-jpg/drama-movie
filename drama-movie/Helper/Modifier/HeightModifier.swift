//
//  HeightModifier.swift
//  drama-movie
//
//  Created by Iqbal Rahman on 2026-01-14.
//

import SwiftUI

struct HeightModifier: ViewModifier {
    @Binding var maxHeight: CGFloat

    func body(content: Content) -> some View {
        content
            .background(
                GeometryReader { proxy in
                    Color.clear
                        .preference(key: HeightPreferenceKey.self, value: proxy.size.height)
                }
            )
            .onPreferenceChange(HeightPreferenceKey.self) { height in
                if height > maxHeight {
                    maxHeight = height
                }
            }
            .frame(height: maxHeight)
    }
}

struct HeightModifierCheckHeight: ViewModifier {
    @Binding var maxHeight: CGFloat

    func body(content: Content) -> some View {
        content
            .background(
                GeometryReader { proxy in
                    Color.clear
                        .preference(key: HeightPreferenceKey.self, value: proxy.size.height)
                }
            )
            .onPreferenceChange(HeightPreferenceKey.self) { height in
                if height > maxHeight {
                    maxHeight = height
                }
            }
    }
}

struct WidthModifier: ViewModifier {
    @Binding var maxWidth: CGFloat
    let alignment: Alignment
    
    init(
        maxWidth: Binding<CGFloat>,
        alignment: Alignment = .center
    ) {
        self._maxWidth = maxWidth
        self.alignment = alignment
    }
    
    func body(content: Content) -> some View {
        content
            .background(
                GeometryReader { proxy in
                    Color.clear
                        .preference(key: WidthPreferenceKey.self, value: proxy.size.width)
                }
            )
            .onPreferenceChange(WidthPreferenceKey.self) { width in
                if width > maxWidth {
                    maxWidth = width
                }
            }
            .frame(width: maxWidth, alignment: alignment)
    }
}

private struct HeightPreferenceKey: PreferenceKey {
    static var defaultValue: CGFloat = 0
    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) {
        value = max(value, nextValue())
    }
}

private struct WidthPreferenceKey: PreferenceKey {
    static var defaultValue: CGFloat = 0
    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) {
        value = max(value, nextValue())
    }
}
