


//
//  ContactInformationSummaryCard.swift
//  Eluxia
//
//  Created by admin on 2/10/25.
//

import SwiftUI

struct ContactInformationSummaryCard: View {
    @EnvironmentObject var passengerVM: PassengerInfoViewModel
    @EnvironmentObject var appRouter: AppRouter
    @EnvironmentObject var userSession: UserSession
    @EnvironmentObject var bookingRouter: BookingRouter

    private enum UI {
        static let hPad: CGFloat = 16
        static let headerHeight: CGFloat = 56
        static let rowInfoHeight: CGFloat = 48
        static let radius: CGFloat = 16
    }

    var body: some View {
        
        VStack(alignment: .leading, spacing: 12) {

        
          VStack(spacing: 0) {
            
            // ===== Header gradient (56) — giống ContactInformationSection =====
            Button {
                
                guard !userSession.isLoggedIn else { return }

                  // 🔹 Lưu snapshot path hiện tại nếu chưa có
                  if passengerVM.pathBeforeLogin.isEmpty {
                      passengerVM.pathBeforeLogin = bookingRouter.path
                      print("SAVE PATH 2:", bookingRouter.path)
                  }

                  // 🔹 Chuyển sang login
                  appRouter.state = .login(source: .passengerInfo)
               // appRouter.goToLogin(from: .passengerInfo)
                
                
                if !passengerVM.isLoggedIn {
                    appRouter.state = .login(source: .passengerInfo)
                    //appRouter.goToLogin(from: .passengerInfo)
                }
            } label: {
                HStack(spacing: 12) {
                    Image(passengerVM.userAvatarName)
                        .resizable()
                        .frame(width: 32, height: 32)
                    
                    Text(headerTitle)
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(.white)
                        .lineLimit(1)
                        .truncationMode(.tail)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    
                    if !passengerVM.isLoggedIn {
                        Image("navi_login")
                            .resizable()
                            .frame(width: 16, height: 16)
                    }
                }
                .padding(.horizontal, UI.hPad)
                .frame(height: UI.headerHeight)
                .background(
                    LinearGradient(
                        colors: [Color(hex: "#3A6BB2"),
                                 Color(hex: "#44BFFF"),
                                 //Color(hex: "#345091")
                                ],
                        startPoint: .top, endPoint: .bottom
                    )
                    .cornerRadius(UI.radius, corners: [.topLeft, .topRight]) // bo góc TRÊN như card kia
                )
            }
            .buttonStyle(.plain)
            
            // ===== Info line (48) — cùng style, cùng padding =====
            HStack(spacing: 8) {
                Image("ticketInfo")
                    .resizable()
                    .frame(width: 20, height: 20)
                
                Text("Ticket(s) will be sent to this person below")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundColor(Color(hex: "#3F95DB"))
                    .lineLimit(1)
                    .truncationMode(.tail)
                
                Spacer(minLength: 0)
                
                Button {
                    passengerVM.activeSheet = .contactInfo
                    
                } label: {
                    Image("editInfo")
                        .resizable()
                        .frame(width: 20, height: 20)
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, UI.hPad)
            .frame(height: UI.rowInfoHeight)
            .background(Color.white)
            
            // ===== Nội dung chi tiết =====
            VStack(alignment: .leading, spacing: 12) {
                InfoRowBullet(
                    title: "Name:",
                    value: passengerVM.model.fullNameUppercased(order: .western) // ✅ bỏ includeTitle
                )
                
                InfoRowBullet(
                    title: "Phone number:",
                    value: passengerVM.model.phoneDisplay
                )
                
                InfoRowBullet(
                    title: "Email:",
                    value: passengerVM.model.email
                )
            }
            .padding(.horizontal, UI.hPad)
            .padding(.vertical, 12)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color.white)
            .cornerRadius(UI.radius, corners: [.bottomLeft, .bottomRight]) // bo góc DƯỚI
        }
    }
        .background(
            RoundedRectangle(cornerRadius: UI.radius)
                .fill(Color.white)
                .shadow(color: Color.black.opacity(0.06), radius: 6, x: 0, y: 3)
        )
        .clipShape(RoundedRectangle(cornerRadius: UI.radius)) // đảm bảo shadow + bo khớp
    }


    // ===== Header text giống ContactInformationSection =====
       private var headerTitle: String {
           if userSession.isLoggedIn, !userSession.userName.isEmpty {
               return "Logged in as \(userSession.userName)"
           } else {
               return "Log in now for more convenient"
           }
       }
    
}

// MARK: - Bulleted info row
struct InfoRowBullet: View {
    let title: String
    let value: String

    var body: some View {
        HStack(alignment: .top, spacing: 8) {
            Circle()
                .fill(Color.black)
                .frame(width: 6, height: 6)
                .padding(.top, 6)

            (Text(title + " ")
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(Color(hex: "#0F1330"))
             +
             Text(value)
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(Color(hex: "#0F1330"))
            )
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}

