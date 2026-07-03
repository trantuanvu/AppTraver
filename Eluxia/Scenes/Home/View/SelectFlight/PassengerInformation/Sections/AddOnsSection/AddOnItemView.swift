//
//  AddOnItemView.swift
//  Eluxia
//
//  Created by admin on 29/9/25.
//

import SwiftUI

struct AddOnItemView: View {
    let title: String
    let subtitle: String
    let imageName: String
    let buttonTitle: String
    let action: () -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Title
            Text(title)
                .font(.system(size: 24, weight: .semibold))
                .foregroundColor(Color(hex: "#081B2F"))
            
            // Subtitle
            Text(subtitle)
                .font(.system(size: 16, weight: .regular))
                .foregroundColor(Color(hex: "#081B2F"))
                .fixedSize(horizontal: false, vertical: true) // ✅ wrap nhiều dòng
            
            // Button
            Button(action: action) {
                Text(buttonTitle)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.white)
                    .frame(width: 92, height: 48)
                    .background(Color(hex: "#345091"))
                    .cornerRadius(12)
            }
            
            // Image
            Image(imageName)
                .resizable()
                .scaledToFit()
                .frame(maxWidth: .infinity)          // ✅ ăn theo bề rộng khả dụng
                .frame(height: 255)
                .clipped()
        }
        .padding(16)
        .frame(maxWidth: .infinity) 
        .background(Color.white)
        .cornerRadius(12)
        .shadow(color: Color.black.opacity(0.08), radius: 8, x: 0, y: 4) // ✅ nổi bật
    }
}
