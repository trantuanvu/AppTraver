//
//  DropdownField.swift
//  Eluxia
//
//  Created by admin on 1/10/25.
//

import SwiftUI


struct DropdownField: View {
    let title: String
    var value: String
    var error: String?
    var onTap: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text("\(title)")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(Color(hex: "#0F1330"))
                Text("*")
                    .foregroundColor(Color(hex: "#EF4444"))
            }

            Button(action: onTap) {
                HStack {
                    Text(value.isEmpty ? "Select" : value)
                        .foregroundColor(value.isEmpty ? Color(hex: "#A1A1AA") : Color(hex: "#0F1330"))
                    Spacer()
                    Image("chevron_down_in")
                        .frame(width: 16,height: 16)
                        .foregroundColor(Color(hex: "#A1A1AA"))
                }
                .padding(.horizontal, 12)
                .frame(height: 50)
                .background(Color.white)
                .cornerRadius(12)
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(error != nil ? Color(hex: "#EF4444") : Color(hex: "#D1D5DB"), lineWidth: 1)
                )
            }

            if let error = error {
                Text(error)
                    .font(.system(size: 12))
                    .foregroundColor(Color(hex: "#EF4444"))
            }
        }
    }
}
