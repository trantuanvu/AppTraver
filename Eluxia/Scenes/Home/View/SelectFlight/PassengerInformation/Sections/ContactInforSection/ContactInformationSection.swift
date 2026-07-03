

import SwiftUI

struct ContactInformationSection: View {
    @EnvironmentObject var passengerVM: PassengerInfoViewModel
    @EnvironmentObject var bookingRouter: BookingRouter
    @EnvironmentObject var appRouter: AppRouter
    @EnvironmentObject var userSession: UserSession


    private enum UI {
        static let hPad: CGFloat = 16
        static let row1Height: CGFloat = 56
        static let rowInfoHeight: CGFloat = 44
        static let cardRadius: CGFloat = 16
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {

           
            // ===== Card =====
            VStack(spacing: 0) {

                // Row 1: Login
                Button(action: {
                    // Lưu path hiện tại
                    
                    guard !userSession.isLoggedIn else { return }

                      // 🔹 Lưu snapshot path hiện tại nếu chưa có
                      if passengerVM.pathBeforeLogin.isEmpty {
                          passengerVM.pathBeforeLogin = bookingRouter.path
                          print("SAVE PATH 1:", bookingRouter.path)
                      }

                      // 🔹 Chuyển sang login
                      appRouter.state = .login(source: .passengerInfo)
                   // appRouter.goToLogin(from: .passengerInfo)
                    
                }) {

                    HStack(spacing: 8) {

                        // ===== AVATAR =====
                        if userSession.isLoggedIn {
                            ZStack {
                                Circle()
                                    .fill(Color(hex: "#E5E7EB"))
                                    .frame(width: 32, height: 32)

                                Text(userSession.avatarLetter)
                                    .font(.system(size: 14, weight: .semibold))
                                    .foregroundColor(Color(hex: "#374151"))
                            }
                        } else {
                            Image("avatar")
                                .resizable()
                                .frame(width: 32, height: 32)
                        }

                       
                        // ===== TEXT =====
                        Text(
                            userSession.isLoggedIn
                            ? "Logged in as \(userSession.userName)"
                            : "Log in now for more convenient"
                        )
                        .font(.system(size: 13, weight: .medium))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .lineLimit(1)

                        // ===== ICON LOGIN (CHỈ KHI CHƯA LOGIN) =====
                        if !userSession.isLoggedIn {
                            Image("navi_login")
                                .resizable()
                                .frame(width: 16, height: 16)
                        }
                    }
                   // .padding(.horizontal, UI.hPad)
                    .frame(height: UI.row1Height)
                    .background(
                        LinearGradient(
                            colors: [
                                Color(hex: "#3A6BB2"),
                                Color(hex: "#44BFFF"),
                               // Color(hex: "#345091")
                            ],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .contentShape(Rectangle())


                    .padding(.horizontal, UI.hPad)
                }
                .buttonStyle(.plain)
                .frame(height: UI.row1Height)
                .background(
                    LinearGradient(
                        colors: [
                            Color(hex: "#3A6BB2"),
                            Color(hex: "#44BFFF"),
                        ],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )

                // Row 2: Info text
                HStack(spacing: 8) {
                    Image("ticketInfo")
                        .resizable()
                        .frame(width: 20, height: 20)

                    Text("Ticket(s) will be sent to this person below")
                        .font(.system(size: 11, weight: .medium))
                        .foregroundColor(Color(hex: "#345091"))
                        .lineLimit(1)
                        .truncationMode(.tail)

                    Spacer(minLength: 0)
                }
                .padding(.horizontal, UI.hPad)
                .frame(height: UI.rowInfoHeight)
                .background(Color.white)

                // Row 3: Button "Add a contact"
                HStack {
                    Button(action: {
                        passengerVM.activeSheet = .contactInfo
                        
                    }) {
                        HStack(spacing: 8) {
                            Image("plus")
                                .resizable()
                                .frame(width: 16, height: 16)

                            Text("Add a contact")
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundColor(Color(hex: "#3A6BB2"))
                        }
                        .frame(maxWidth: .infinity)
                        .frame(height: 40)
                        .background(Color.white)
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(Color(hex: "#3A6BB2"), lineWidth: 1.5)
                        )
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                        .shadow(
                            color: Color(hex: "#3A6BB2").opacity(0.06),
                            radius: 8, x: 0, y: 2
                        )
                    }
                    .buttonStyle(.plain)
                }
                .padding(.horizontal, UI.hPad)
                .padding(.vertical, 6)
                .background(Color.white)
            }
            .background(Color(hex: "#ECF4FB"))
            .cornerRadius(UI.cardRadius)
            .shadow(color: Color.black.opacity(0.06), radius: 6, x: 0, y: 3)
        }
        // để section fill đúng khung 340 từ parent, không thêm padding ngang nữa
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
