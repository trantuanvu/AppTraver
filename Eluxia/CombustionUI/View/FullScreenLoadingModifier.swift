//
//  FullScreenLoadingModifier.swift
//  Eluxia
//
//  Created by admin on 8/11/25.
//

import SwiftUI

struct FullScreenLoadingModifier: ViewModifier {
    let isLoading: Bool
    let title: String

    func body(content: Content) -> some View {
        content
            .overlay {
                if isLoading {
                    LoadingOverlay(title: title)
                        .ignoresSafeArea()
                        .zIndex(9999)
                }
            }
            .allowsHitTesting(!isLoading)
    }
}

extension View {
    func fullScreenLoading(_ isLoading: Bool, title: String = "Loading...") -> some View {
        self.modifier(FullScreenLoadingModifier(isLoading: isLoading, title: title))
    }
}



