//
//  PriceInfoView.swift
//  Eluxia
//
//  Created by admin on 18/9/25.
//

import SwiftUI

struct PriceInfoView: View {
    let avgPrice: String
    
    var body: some View {
        HStack(spacing: 4) {
//            Text("đ")
//                .font(.system(size: 14, weight: .medium))
//                .foregroundColor(Color(hex: "#345091"))
            
            Text(avgPrice)
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(Color(hex: "#0F1330"))
            
            Text("/pax")
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(Color(hex: "#0F1330"))
        }
    }
}
