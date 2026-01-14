//
//  ViewExtension.swift
//  drama-movie
//
//  Created by Iqbal Rahman on 2026-01-14.
//

import SwiftUI

extension View {
    func shimmer() -> some View {
        modifier(Shimmer())
    }
}
