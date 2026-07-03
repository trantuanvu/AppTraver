//
//  ServiceFeeItemView.swift
//  Eluxia
//
//  Created by admin on 29/9/25.
//

import SwiftUI

struct ServiceFeeItemView: View {
    let currencyCode: String
    let serviceFee: Double
    
    var body: some View {
        VStack(spacing: 8) {
            HStack {
                Text("Service fee")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(Color(hex: "#0F1330"))
                
                Spacer()
                
                Text(
                    PriceUtils.formatPrice(
                        currencyCode: currencyCode,
                        amount: serviceFee
                    )
                )
                .font(.system(size: 16, weight: .medium))
                .foregroundColor(Color(hex: "#0F1330"))
            }
            
            // Separator
            DashedDividerPriceDetails(color: Color(hex: "#B4A4CB"), dash: [6, 3])
                .padding(.top, 8)
        }
    }
}
