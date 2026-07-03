

import SwiftUI

struct LoginTextField: View {

    var icon: String
    var placeholder: String
    @Binding var text: String
    @Binding var emailError: String?

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {

            TextField(placeholder, text: $text)
                .font(.system(size: 16))
                .foregroundColor(Color(hex: "#0F1330"))
               // .padding(.horizontal, 24)
                .frame(height: 50)
                .padding(.leading, 14)
                .background(Color.white)
                .cornerRadius(12)
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(
                            emailError != nil
                            ? Color.red
                            : Color(hex: "#D1D5DB"),
                            lineWidth: 1.5
                        )
                )
                // ✅ QUAN TRỌNG – HIỆN CON TRỎ
                .tint(Color(hex: "#345091"))
                .accentColor(Color(hex: "#345091"))
                .keyboardType(.emailAddress)
                .autocapitalization(.none)

            if let error = emailError {
                Text(error)
                    .font(.system(size: 14))
                    .foregroundColor(Color(hex: "#DC2626"))
            }
        }
    }
}

