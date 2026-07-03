//
//  ValidationOverlayModifier.swift
//  Eluxia
//
//  Created by admin on 7/11/25.
//

import SwiftUI

// ✅ NEW FILE: dùng chung cho mọi màn
struct ValidationOverlayModifier: ViewModifier {
    @ObservedObject var homeVM: HomeViewModel
    func body(content: Content) -> some View {
        content.overlay {
            if homeVM.validation.isShown {
                ZStack {
                    Color.black.opacity(0.35)
                        .ignoresSafeArea()
                        .onTapGesture {} // chỉ OK mới đóng
                    ValidationPopupView(message: homeVM.validation.message) {
                        homeVM.hideValidation()
                    }
                }
                .transition(.scale.combined(with: .opacity))
                .zIndex(9999)
            }
        }
    }
}

extension View {
    func validationOverlay(_ homeVM: HomeViewModel) -> some View {
        modifier(ValidationOverlayModifier(homeVM: homeVM))
    }
}
