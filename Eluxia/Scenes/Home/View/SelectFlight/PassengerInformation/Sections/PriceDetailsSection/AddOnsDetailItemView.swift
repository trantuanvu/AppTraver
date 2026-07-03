//
//  AddOnsDetailItemView.swift
//  Eluxia
//
//  Created by admin on 29/9/25.
//

import SwiftUI



struct AddOnsDetailItemView: View {
    let addOns: [AddOnModel]
    let currencyCode: String
    
    @State private var isExpanded: Bool = false
    
    private var totalPrice: Double {
        addOns.reduce(0) { $0 + (Double($1.quantity) * $1.price) }
    }
    
    var body: some View {
        VStack(spacing: 8) {
            // Header
            HStack {
                Text("Add-ons")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(Color(hex: "#0F1330"))
                
                Spacer()
                
                Text(
                    PriceUtils.formatPrice(
                        currencyCode: currencyCode,
                        amount: totalPrice
                    )
                )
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
                    ForEach(addOns) { addOn in
                        HStack {
                            Text("\(addOn.title) (x\(addOn.quantity))")
                                .font(.system(size: 14, weight: .medium))
                                .foregroundColor(Color(hex: "#71717A"))
                            
                            Spacer()
                            
                            Text(
                                PriceUtils.formatPrice(
                                    currencyCode: currencyCode,
                                    amount: Double(addOn.quantity) * addOn.price
                                )
                            )
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(Color(hex: "#0F1330"))
                        }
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
