//
//  PriceDetailItemRowAPI.swift
//  Eluxia
//
//  Created by admin on 9/11/25.
//

// ✅ NEW FILE: PriceDetailItemRowAPI.swift
import SwiftUI

struct PriceDetailItemRowAPI: View {
    let line: PriceLine
    @State private var isExpanded = false

    var body: some View {
        VStack(spacing: 8) {
            HStack {
                Text("\(line.quantity) x \(PriceUtils.passengerTypeText(line.passengerType))")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(Color(hex: "#0F1330"))
                Spacer()
                Text(PriceUtils.formatPrice(currencyCode: line.currencyCode, amount: line.totalPrice)) // ✅ total từ API
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(Color(hex: "#0F1330"))
                Button { withAnimation { isExpanded.toggle() } } label: {
                    Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
                        .foregroundColor(Color(hex: "#345091"))
                }
            }

            if isExpanded {
                VStack(spacing: 8) {
                    HStack {
                        Text("Flight fare").foregroundColor(Color(hex: "#71717A")).font(.system(size: 14, weight: .medium))
                        Spacer()
                        Text("\(line.quantity) x " + PriceUtils.formatPrice(currencyCode: line.currencyCode, amount: line.baseFare)) // ✅ baseFare từ API
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(Color(hex: "#0F1330"))
                    }
                    HStack {
                        Text("Airline taxes and fees").foregroundColor(Color(hex: "#71717A")).font(.system(size: 14, weight: .medium))
                        Spacer()
                        Text("\(line.quantity) x " + PriceUtils.formatPrice(currencyCode: line.currencyCode, amount: line.taxesFee)) // ✅ taxesFee từ API
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(Color(hex: "#0F1330"))
                    }
                }
                .padding(.leading, 8)
            }

            DashedDividerPriceDetails(color: Color(hex: "#B4A4CB"), dash: [6,3]).padding(.top, 8)
        }
    }
}
