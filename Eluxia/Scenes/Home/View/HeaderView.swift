



import SwiftUI

struct HeaderView: View {

    @EnvironmentObject var userSession: UserSession

    @Binding var showLanguageCurrencySheet: Bool
    @Binding var selectedLanguage: String
    @Binding var selectedCurrency: String
    @Binding var selectedLanguageCode: String

    var onSignInTapped: () -> Void

    var body: some View {
        HStack(spacing: 0) {

            HStack(spacing: 12) {

                // =====================
                // AVATAR
                // =====================
                Button {
                   
                    if !userSession.isLoggedIn {
                        onSignInTapped()
                        print("Tap Sign in!!!")
                    }
                } label: {

                    if userSession.isLoggedIn {
                        // ✅ SAU LOGIN – avatar chữ cái
                        ZStack {
                            Circle()
                                .fill(Color(hex: "#E5E7EB")) // xám nhạt đẹp
                                .frame(width: 50, height: 50)

                            Text(userSession.avatarLetter)
                                .font(.system(size: 20, weight: .semibold))
                                .foregroundColor(Color(hex: "#374151")) // xám đậm
                        }
                    } else {
                        // ❌ CHƯA LOGIN – GIỮ UI CŨ
                        Image("avatar")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 50, height: 50)
                            .clipShape(Circle())
                    }
                }

                // =====================
                // TEXT SIGN IN / USER
                // =====================
                Button {
                    if !userSession.isLoggedIn {
                        onSignInTapped()
                        print("Tap Sign in!!!")
                    }
                } label: {
                    VStack(alignment: .leading, spacing: 2) {

                        Text(
                            userSession.isLoggedIn
                            ? "Hi, \(userSession.userName)"
                            : "Sign in"
                        )
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.black)
                        .lineLimit(1)

                        Text(
                            userSession.isLoggedIn
                            ? "Let's get started!"
                            : "Or Sign up"
                        )
                        .font(.system(size: 10, weight: .regular))
                        .foregroundColor(Color(hex: "#0F1330"))
                        .lineLimit(1)
                    }
                }
                .disabled(userSession.isLoggedIn)
                .opacity(userSession.isLoggedIn ? 0.85 : 1)

                Spacer()

                // =====================
                // LANGUAGE / CURRENCY
                // =====================
                Button {
                    showLanguageCurrencySheet = true
                } label: {
                    HStack(spacing: 6) {
                        Image("globle")
                            .resizable()
                            .frame(width: 20, height: 20)
                            .scaledToFit()

                        Text("\(selectedLanguage) | \(selectedCurrency)")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(Color(hex: "#0F1330"))

                        Image("chevron_down")
                    }
                    .frame(width: 140, height: 40)
                    .background(.ultraThinMaterial)
                    .cornerRadius(8)
                    .overlay(
                        RoundedRectangle(cornerRadius: 8)
                            .stroke(Color.white.opacity(0.6), lineWidth: 1)
                    )
                }
            }
            .padding(.horizontal, 16)
            .padding(.top, 30)
        }
    }
}
