//
//  AreaCodeField.swift
//  Eluxia
//
//  Created by admin on 29/3/26.
//

import SwiftUI


struct AreaCodeField: View {
    var value: String
    var error: String?
    var isRequired: Bool = false
    var placeholder: String = "(Ex: 924)"
    var onTap: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {

            // LABEL
            HStack(spacing: 4) {
                Text("Area code")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(Color(hex: "#0F1330"))

                if isRequired {
                    Text("*")
                        .foregroundColor(Color(hex: "#EF4444"))
                }
            }

            // BUTTON
            Button(action: onTap) {
                HStack {
                    Text(value.isEmpty ? placeholder : value)
                        .font(.system(size: 14))
                        .foregroundColor(
                            value.isEmpty
                            ? Color(hex: "#9CA3AF") // gray placeholder
                            : Color(hex: "#0F1330")
                        )

                    Spacer()

                    Image("chevron_down_in")
                        .resizable()
                        .frame(width: 16, height: 16)
                        .foregroundColor(Color(hex: "#A1A1AA"))
                }
                .padding(.horizontal, 12)
                .frame(height: 50)
                .background(Color.white)
                .cornerRadius(12)
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(
                            error != nil
                            ? Color(hex: "#EF4444")
                            : Color(hex: "#D1D5DB"),
                            lineWidth: 1
                        )
                )
            }

            // ERROR
            if let error {
                Text(error)
                    .font(.system(size: 12))
                    .foregroundColor(Color(hex: "#EF4444"))
            }
        }
    }
}
