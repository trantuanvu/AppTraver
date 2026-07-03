//
//  CustomTextField.swift
//  Eluxia
//
//  Created by admin on 30/9/25.
//

import SwiftUI

struct CustomTextField: View {
    let title: String
    @Binding var text: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(Color(hex: "#0F1330"))
            
            TextField("Enter \(title.lowercased())", text: $text)
                .padding()
                .background(Color.white)
                .cornerRadius(10)
                .shadow(color: Color.black.opacity(0.05), radius: 4, x: 0, y: 2)
        }
    }
}
