


import  SwiftUI

struct PasswordField: View {

    @Binding var text: String
    @Binding var isHidden: Bool
    var placeholder: String = "Password"
    var error: String?   // 🔥 THÊM

    var body: some View {

        VStack(alignment: .leading, spacing: 4) {

            HStack {

                Group {
                    if isHidden {
                        SecureField(placeholder, text: $text)
                    } else {
                        TextField(placeholder, text: $text)
                    }
                }
                .padding(.leading, 14)
                .font(.system(size: 16))
                .foregroundColor(Color(hex: "#0F1330"))
                .tint(Color(hex: "#345091"))

                Spacer()

                Button {
                    isHidden.toggle()
                } label: {
                    Image(systemName: isHidden ? "eye.slash" : "eye")
                        .foregroundColor(.black)
                        .font(.system(size: 14))
                }
                .padding(.trailing, 14)
            }
           // .padding(.horizontal, 14)
            .frame(maxWidth: .infinity)
            .frame(height: 50)
            .background(Color.white)
            .cornerRadius(12)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(
                        error != nil ? Color.red : Color(hex: "#D1D5DB"), // 🔥 BORDER ĐỎ
                        lineWidth: 1.5
                    )
            )

            // 🔥 ERROR TEXT
            if let error = error {
                Text(error)
                    .font(.system(size: 14))
                    .foregroundColor(Color(hex: "#DC2626"))
                    .padding(.horizontal, 4)
            }
        }
        .autocapitalization(.none)
    }
}
