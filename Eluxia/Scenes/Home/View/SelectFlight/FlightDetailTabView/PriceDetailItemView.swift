//
//  PriceDetailItemView.swift
//  Eluxia
//
//  Created by admin on 22/9/25.
//

import SwiftUI

// MARK: - Item View
struct PriceDetailItemView: View {
    let model: PriceDetailModel
    @State private var isExpanded: Bool = false
    
    var totalPrice: Double {
        Double(model.quantity) * (model.baseFare + model.taxes)
    }
    
    var body: some View {
        VStack(spacing: 8) {
            // Header
            HStack {
                Text("\(model.quantity) x \(PriceUtils.passengerTypeText(model.passengerType))")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(Color(hex: "#0F1330"))
                
                Spacer()
                
                Text(PriceUtils.formatPrice(currencyCode: model.currencyCode, amount: totalPrice))
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(Color(hex: "#0F1330"))
                
                Button(action: {
                    withAnimation {
                        isExpanded.toggle()
                    }
                }) {
                    Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
                        .foregroundColor(Color(hex: "#345091"))
                }
            }
            
            if isExpanded {
                VStack(spacing: 8) { 
                    // Flight Fare
                    HStack {
                        Text("Flight fare")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(Color(hex: "#71717A"))
                        Spacer()
                        Text("\(model.quantity) x \(PriceUtils.formatPrice(currencyCode: model.currencyCode, amount: model.baseFare))")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(Color(hex: "#0F1330"))
                    }
                    
                    // Taxes
                    HStack {
                        Text("Airline taxes and fees")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(Color(hex: "#71717A"))
                        Spacer()
                        Text("\(model.quantity) x \(PriceUtils.formatPrice(currencyCode: model.currencyCode, amount: model.taxes))")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(Color(hex: "#0F1330"))
                    }
                }
                .padding(.leading, 8)
            }
            
            // Separator
            DashedDividerPriceDetails(color: Color(hex: "#B4A4CB"), dash: [6, 3])
                .padding(.top, 8)
        }
    }
}
