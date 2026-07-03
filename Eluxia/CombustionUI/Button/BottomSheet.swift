//
//  BottomSheet.swift
//  Eluxia
//
//  Created by admin on 15/9/25.
//

import SwiftUI

struct BottomSheet<Content: View>: View {
    @Binding var isPresented: Bool
    let content: () -> Content
    
    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .bottom) {
                if isPresented {
                    // Overlay
                    BlurView(style: .systemUltraThinMaterial)
                        .ignoresSafeArea()
                        .overlay(Color.black.opacity(0.35))
                        .onTapGesture {
                            close()
                        }
                        .transition(.opacity)
                        .zIndex(1)
                    
                    // Sheet content
                    VStack(spacing: 0) {
                        content()
                    }
                    .frame(maxWidth: .infinity)
                    .background(Color(hex: "#F2F3F8"))
                    .cornerRadius(28, corners: [.topLeft, .topRight])
                    .transition(.move(edge: .bottom))
                    .zIndex(2)
                }
            }
            .animation(.spring(response: 0.35, dampingFraction: 0.8), value: isPresented)
        }
    }
    
    private func close() {
        withAnimation {
            isPresented = false
        }
    }
}
