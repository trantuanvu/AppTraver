//
//  AirportInfoView.swift
//  Eluxia
//
//  Created by admin on 14/9/25.
//
import SwiftUI

struct AirportInfoView: View {
    let code: String
    let city: String
    
    var body: some View {
        VStack(spacing: 2) {
            Text(code)
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(Color(hex: "#0F1330"))
            
            Text(city)
                .font(.system(size: 10, weight: .medium))
                .foregroundColor(Color(hex: "#71717A"))
                .lineLimit(1)                 // chỉ 1 dòng
               // .minimumScaleFactor(0.85)      // thu nhỏ nếu quá dài
               // .truncationMode(.tail)        // nếu vẫn dài quá thì thêm "..."
        }
        .frame(maxWidth: 100) // giữ gọn layout
    }
}
