//
//  FilterButton.swift
//  Eluxia
//
//  Created by admin on 12/10/25.
//

import SwiftUI

// 🆕 FilterButton: fixed size & badge
struct FilterButton: View {
    let count: Int
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 8) {
                Image("filter")
                    .resizable()
                    .frame(width: 16, height: 16)

                Text("Filter")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(Color(hex: "#F59E0B"))

                // Badge only when count > 0
                if count > 0 {
                    ZStack {
                        Circle()
                            .fill(Color(hex: "#F59E0B"))
                            .frame(width: 20, height: 20)
                        Text("\(count)")
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundColor(.white)
                    }
                    .transition(.opacity.combined(with: .scale))
                }
            }
            .frame(width: 114, height: 40)
            .background(count > 0 ? Color(hex: "#FEF5E7") : Color.white.opacity(0.9))
            .cornerRadius(12)
        }
        .buttonStyle(.plain)
        .animation(.spring(response: 0.3, dampingFraction: 0.8), value: count)
    }
}
