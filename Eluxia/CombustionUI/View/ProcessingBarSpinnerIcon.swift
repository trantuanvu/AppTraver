//
//  ProcessingBarSpinnerIcon.swift
//  Eluxia
//
//  Created by admin on 17/11/25.
//

import SwiftUI

struct ProcessingBarSpinnerIcon: View {
    @State private var isAnimating = false
    let color: Color = Color(hex: "#F59E0B")

    var body: some View {
        GeometryReader { geo in
            let size = min(geo.size.width, geo.size.height)
            let lineWidth = size * 0.10
            let radius = size * 0.5

            ZStack {
                ForEach(0..<12, id: \.self) { index in
                    Capsule()
                        .fill(color.opacity(opacity(for: index)))
                        .frame(width: lineWidth, height: size * 0.28)
                        .offset(y: -radius * 0.55)
                        .rotationEffect(.degrees(Double(index) / 12.0 * 360.0))
                }
            }
            .frame(width: size, height: size)
            .rotationEffect(.degrees(isAnimating ? 360 : 0))
            .animation(
                .linear(duration: 1.0)
                    .repeatForever(autoreverses: false),
                value: isAnimating
            )
            .onAppear {
                isAnimating = true
            }
        }
    }

    // Cho cảm giác “đuôi mờ” khi quay
    private func opacity(for index: Int) -> Double {
        // index càng gần 11 càng đậm
        let base = Double(index) / 11.0
        return 0.2 + 0.8 * base
    }
}
