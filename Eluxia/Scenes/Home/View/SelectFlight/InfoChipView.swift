//
//  InfoChipView.swift
//  Eluxia
//
//  Created by admin on 14/9/25.
//
import SwiftUI

struct InfoChipView: View {
    let text: String
    var compact: Bool = false

    var body: some View {
        Text(text)
            .font(.system(size: compact ? 9 : 10, weight: .medium))
            .foregroundColor(Color(hex: "#3F95DB"))
            .padding(.horizontal, compact ? 8 : 10)
            .frame(height: compact ? 18 : 20)
            .background(
                LinearGradient(
                    colors: [Color(hex: "#ECF9FF"), Color(hex: "#EDEEF2")],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .cornerRadius(compact ? 9 : 10)
            .overlay(
                RoundedRectangle(cornerRadius: compact ? 9 : 10)
                    .stroke(Color(hex: "#ECF9FF"), lineWidth: 0.5)
            )
            .shadow(color: Color.black.opacity(0.05), radius: 1, x: 0, y: 1)
            .fixedSize(horizontal: false, vertical: true)
    }
}

