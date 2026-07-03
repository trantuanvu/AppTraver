//
//  ButtonField.swift
//  Eluxia
//
//  Created by admin on 29/10/25.
//

import SwiftUI

struct ButtonField: View {
    let title: String
    let icon: String
    let placeholder: String
    let displayText: String
    let isActive: Bool
    let onTap: () -> Void
    let error: String?

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
//            Text(title)
//                .font(.system(size: 14, weight: .medium))
//                .foregroundColor(Color(hex: "#0F1330"))
            HStack {
                Text("\(title)")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(Color(hex: "#0F1330"))
                Text("*")
                    .foregroundColor(Color(hex: "#EF4444"))
            }

            Button(action: onTap) {
                HStack(spacing: 10) {
                    Image(icon)
                        .resizable()
                        .frame(width: 20, height: 20)

                    Text(isActive ? displayText : placeholder)
                        .font(.system(size: 14, weight: .regular))
                        .foregroundColor(isActive ? Color(hex: "#1E293B") : Color(hex: "#A1A1AA"))

                    Spacer()
                    Image("chevron_down_in") // nếu bạn có asset, không thì bỏ
                        .resizable()
                        .frame(width: 20, height: 20)
                        .opacity(0.6)
                }
                .padding(.horizontal, 12)
                .frame(height: 48)
                .background(Color.white)
                .cornerRadius(12)
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(Color(hex: "#E5E7EB"), lineWidth: 1)
                )
            }
            .buttonStyle(.plain)

            if let error, !error.isEmpty {
                Text(error)
                    .font(.system(size: 12, weight: .regular))
                    .foregroundColor(.red)
            }
        }
    }
}
