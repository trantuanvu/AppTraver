//
//  BookingStatusIconView.swift
//  Eluxia
//
//  Created by admin on 17/11/25.
//

import SwiftUI

struct BookingStatusIconView: View {
    let status: String?

    var body: some View {
        Group {
            if status == "CONFIRMED" {
                ConfirmCheckIcon()
            } else {
                ProcessingSpinnerIcon()
            }
        }
    }
}


struct ConfirmCheckIcon: View {
    @State private var animate = false

    var body: some View {
        ZStack {
            Circle()
                .fill(Color(hex: "#16A34A").opacity(0.15))
                .scaleEffect(animate ? 1.2 : 0.8)
                .opacity(animate ? 0 : 1)

            Circle()
                .fill(Color(hex: "#16A34A"))

            Image(systemName: "checkmark")
                .font(.system(size: 12, weight: .bold))
                .foregroundColor(.white)
        }
        .scaleEffect(animate ? 1 : 0.5)
        .onAppear {
            withAnimation(.spring(response: 0.45, dampingFraction: 0.7)) {
                animate = true
            }
        }
    }
}


struct ProcessingSpinnerIcon: View {
    @State private var isAnimating = false

    var body: some View {
        ZStack {
            Circle()
                .stroke(Color(hex: "#F59E0B").opacity(0.2), lineWidth: 3)

            Circle()
                .trim(from: 0, to: 0.7)
                .stroke(Color(hex: "#F59E0B"), style: StrokeStyle(lineWidth: 3, lineCap: .round))
                .rotationEffect(.degrees(isAnimating ? 360 : 0))
        }
        .onAppear {
            withAnimation(
                .linear(duration: 0.8)
                    .repeatForever(autoreverses: false)
            ) {
                isAnimating = true
            }
        }
    }
}
