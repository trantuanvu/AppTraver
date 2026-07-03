//
//  MinMaxInputView.swift
//  Eluxia
//
//  Created by admin on 16/9/25.
//

import SwiftUI

struct MinMaxInputView: View {
    let title: String
    @Binding var value: Double
    
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(Color(hex: "#0E2633"))
            Text(formatCurrency(value))
                .font(.system(size: 14))
                .foregroundColor(Color(hex: "#0E2633"))
                .frame(width: 165, height: 40)
                .background(Color(hex: "#F3F4F6"))
                .cornerRadius(6)
                .overlay(RoundedRectangle(cornerRadius: 6).stroke(Color(hex: "#D1D5DB"), lineWidth: 1))
        }
    }
    
    private func formatCurrency(_ v: Double) -> String {
        let nf = NumberFormatter()
        nf.numberStyle = .decimal
        nf.minimumFractionDigits = 2
        nf.maximumFractionDigits = 2
        nf.groupingSeparator = ","
        nf.locale = Locale(identifier: "en_US") // adjust if you want different locale
        let s = nf.string(from: NSNumber(value: v)) ?? String(format: "%.2f", v)
        return "$\(s)"
    }

}
