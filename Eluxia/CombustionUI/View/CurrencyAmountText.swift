//
//  CurrencyAmountText.swift
//  Eluxia
//
//  Created by admin on 12/10/25.
//


import SwiftUI

struct CurrencyAmountText: View {
    let currencyCode: String
    let amount: Double
    var bigSize: CGFloat = 30        // main amount size
    var symSize: CGFloat = 18        // symbol size
    var symOffset: CGFloat = -10     // move symbol a bit lower (negative moves down)

    var body: some View {
        HStack(spacing: 2) {
            Text(PriceUtils.symbol(for: currencyCode))
                .font(.system(size: symSize, weight: .medium))
                .baselineOffset(symOffset) // ⬅️ lower the symbol a touch
            Text(PriceUtils.formatAmount(
                amount,
                fractionDigits: currencyCode.uppercased() == "VND" ? 0 : 2
            ))
            .font(.system(size: bigSize, weight: .semibold))
            .monospacedDigit() // nicer alignment for numbers
        }
        .foregroundColor(Color(hex: "#0F1330"))
    }
}
