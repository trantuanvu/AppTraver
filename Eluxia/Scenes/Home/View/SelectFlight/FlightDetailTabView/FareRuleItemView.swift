//
//  FareRuleItemView.swift
//  Eluxia
//
//  Created by admin on 22/9/25.
//

import SwiftUI


struct FareRuleItemView: View {
    let item: FareRuleItem
    
    var body: some View {
        HStack(alignment: .top, spacing: 8) {
            // Chấm tròn đen
            Circle()
                .fill(Color.black)
                .frame(width: 6, height: 6)
                .padding(.top, 6)
            
            VStack(alignment: .leading, spacing: 6) {

                
                if !item.category.isEmpty {
                                Text(item.category)
                                    .font(.system(size: 16, weight: .semibold))
                                    .foregroundColor(Color(hex: "#0F1330"))
                            }
                            if item.isLink {
                                // hiển thị chuỗi URL (chỉ để user biết), bản thân WebView hiển thị ở Tab (xem dưới)
                                Text(item.rules._fr_trimAndUnescape)
                                    .font(.system(size: 14))
                                    .foregroundColor(Color(hex: "#345091"))
                                    .lineLimit(3)
                            } else {
                                Text(item.rules)
                                    .font(.system(size: 14))
                                    .foregroundColor(Color(hex: "#0F1330"))
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                
            }
        }
        .padding(.vertical, 8)
    }
}
