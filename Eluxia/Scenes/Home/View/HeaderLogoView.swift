

import SwiftUI

struct HeaderLogoView: View {
    var onLangTap: () -> Void = {}
    var onAvatarTap: () -> Void = {}

    private let contentHeight: CGFloat = 64
    @EnvironmentObject var userSession: UserSession

    var body: some View {
        ZStack(alignment: .top) {
            // Nền gradient bám mép trên
            LinearGradient(
                gradient: Gradient(colors: [
                    Color(hex: "#3A6BB2"),
                    Color(hex: "#44BFFF")
                   // Color(hex: "#345091")
                ]),
                startPoint: .bottom,
                endPoint: .top
            )
            .ignoresSafeArea(edges: .top)

            HStack {
                // Logo trái
                Image("logo_eluxia")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 120)

                Spacer()

                // Chip ngôn ngữ + avatar (cùng 1 hàng)
                HStack(spacing: 12) {
                    Button(action: onLangTap) {
                        HStack(spacing: 6) {
                            Image("globle")
                                .resizable()
                                .frame(width: 20, height: 20)
                                .cornerRadius(4)
                            Text("EN | USD")
                                .font(.system(size: 14, weight: .medium))
                                .foregroundColor(Color(hex: "#0F1330"))
                            Image("chevron_down")
                                .resizable()
                                .frame(width: 12, height: 12)
                                .foregroundColor(.white)
                        }
                        .padding(.horizontal, 8)
                        .frame(height: 40)
                        .background(
                            RoundedRectangle(cornerRadius: 8, style: .continuous)
                                .fill(.white)
                                .opacity(0.25)   // 👈 KIỂM SOÁT ĐỘ TRẮNG
                        )
                        .cornerRadius(8)
                        .overlay(
                            RoundedRectangle(cornerRadius: 8, style: .continuous)
                                .stroke(Color.white.opacity(0.6), lineWidth: 1)
                        )
                        .clipShape(
                            RoundedRectangle(cornerRadius: 8, style: .continuous)
                        )
                    }
                    

                    Button(action: onAvatarTap) {
                                           if userSession.isLoggedIn {
                                               // ✅ SAU LOGIN – avatar chữ cái
                                               ZStack {
                                                   Circle()
                                                       .fill(Color(hex: "#E5E7EB"))
                                                       .frame(width: 40, height: 40)

                                                   Text(userSession.avatarLetter)
                                                       .font(.system(size: 18, weight: .semibold))
                                                       .foregroundColor(Color(hex: "#374151"))
                                               }
                                           } else {
                                               // ❌ CHƯA LOGIN – avatar image
                                               Image("avartar_defaul")
                                                   .resizable()
                                                   .scaledToFill()
                                                   .frame(width: 40, height: 40)
                                                   .clipShape(Circle())
                                           }
                                       }
                                   
                    
                }
            }
            .padding(.horizontal, 16)
            // ✅ chỉ padding 10pt, KHÔNG cộng safe-top ở đây
            .padding(.top, 44)
          //  .frame(height: contentHeight, alignment: .top)
        }
        // ✅ Tổng chiều cao = safe-top + contentHeight (đã đủ tránh tai thỏ)
        .frame(height: topSafeArea() + contentHeight)
    }

    private func topSafeArea() -> CGFloat {
        UIApplication.shared.connectedScenes
            .compactMap { ($0 as? UIWindowScene)?.keyWindow }
            .first?.safeAreaInsets.top ?? 0
    }
}
