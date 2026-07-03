//
//  BottomSheetContainer.swift
//  Eluxia
//
//  Created by admin on 30/9/25.
//

import SwiftUI

struct BottomSheetContainer<Content: View>: View {
    @Binding var isPresented: Bool
    var maxHeight: CGFloat
    var content: () -> Content

    var body: some View {
        ZStack {
            if isPresented {
                // Nền mờ
                Color.black.opacity(0.4)
                    .ignoresSafeArea()
                    .onTapGesture {
                        withAnimation { isPresented = false }
                    }

                // Full screen container
                VStack {
                    Spacer() // ✅ đẩy sheet xuống đáy

                    VStack(spacing: 0) {
                        Capsule()
                            .fill(Color(hex: "#3F95DB"))
                            .frame(width: 100, height: 5)
                            .padding(.top, 10)

                        content()
                            .padding(.top, 8)
                    }
                    .frame(maxWidth: .infinity)
                    .frame(maxHeight: maxHeight) // chiều cao sheet
                    .background(Color(hex: "#ECF4FB"))
                    .cornerRadius(24, corners: [.topLeft, .topRight])
                    .shadow(radius: 10)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                }
                .ignoresSafeArea(edges: .bottom) // ✅ không chừa khoảng trống dưới
            }
        }
        .animation(.easeInOut, value: isPresented)
        .zIndex(9999)
    }
}


extension View {
    @ViewBuilder
    func ifLet<T, Content: View>(_ value: T?, transform: (Self, T) -> Content) -> some View {
        if let v = value {
            transform(self, v)
        } else {
            self
        }
    }
}
