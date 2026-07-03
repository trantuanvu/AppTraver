//
//  PriceDetailTabView.swift
//  Eluxia
//
//  Created by admin on 22/9/25.
//

import SwiftUI

struct PriceDetailTabView: View {
    let items: [PriceDetailModel]
    var onDone: (() -> Void)? = nil
    let totalText: String
    var total: Double {
        items.reduce(0) { $0 + (Double($1.quantity) * ($1.baseFare + $1.taxes)) }
    }
    
    var body: some View {
        VStack(spacing: 16) {
            ScrollView {
                VStack(spacing: 16) {
                    ForEach(items) { item in
                        PriceDetailItemView(model: item)
                    }
                    
                    // MARK: - Tổng
                    HStack {
                        Text("Total")
                            .font(.system(size: 20, weight: .semibold))
                            .foregroundColor(Color(hex: "#0F1330"))
                        
                        Spacer()
                        
//                        Text(items.first?.currencyCode.uppercased() == "VND" ? "đ" : "$")
//                      
//                            .font(.system(size: 18, weight: .medium))
//                            .foregroundColor(Color(hex: "#345091"))
//                            .padding(.trailing,-8)
//                            .padding(.bottom, -16)
                        
                      //  Text("\(total)")
//                        Text(totalText)
//                            .font(.system(size: 30, weight: .semibold))
//                            .foregroundColor(Color(hex: "#0F1330"))
                        
                        CurrencyAmountText(currencyCode: items.first?.currencyCode ?? "USD",
                                              amount: items.reduce(0) { $0 + (Double($1.quantity) * ($1.baseFare + $1.taxes)) })
                    }
                    .padding(.top, 12)
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 20)
                .padding(.bottom, 60) // chừa chỗ cho button Done
            }
            
            // MARK: - Done Button
            Button(action: {
                onDone?()
            }) {
                Text("Done")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity, minHeight: 50)
                    .background(Color(hex: "#3A6BB2"))
                    .cornerRadius(12)
                    .shadow(color: .black.opacity(0.15), radius: 4, x: 0, y: 2)
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 20)
        }
    }
}
