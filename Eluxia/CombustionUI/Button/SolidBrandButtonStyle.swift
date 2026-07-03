//
//  SolidBrandButtonStyle.swift
//  Eluxia
//
//  Created by admin on 9/11/25.
//

import SwiftUI

// MARK: - Reusable solid brand button
struct SolidBrandButtonStyle: ButtonStyle {
    var height: CGFloat = 50
    var radius: CGFloat = 12
    var hex: String = "#3A6BB2"
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .foregroundColor(.white)
            .font(.system(size: 16, weight: .semibold))
            .frame(height: height)
            .frame(maxWidth: .infinity)
            .background(Color(hex: hex))
            .cornerRadius(radius)
            .opacity(configuration.isPressed ? 0.88 : 1)
            .contentShape(RoundedRectangle(cornerRadius: radius))
    }
}
