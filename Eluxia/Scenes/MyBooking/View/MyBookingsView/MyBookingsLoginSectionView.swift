//
//  MyBookingsLoginSectionView.swift
//  Eluxia
//
//  Created by admin on 1/12/25.
//

import SwiftUI

struct MyBookingsLoginSectionView: View {
    @EnvironmentObject var passengerVM: PassengerInfoViewModel
    @EnvironmentObject var appRouter: AppRouter

    private enum UI {
        static let radius: CGFloat = 16
        static let hPad: CGFloat   = 16
        static let height: CGFloat = 50
    }

    private var titleText: String {
        if passengerVM.isLoggedIn, let name = passengerVM.userName, !name.isEmpty {
            return "Logged in as \(name)"
        } else {
            return "Log in now for more convenient"
        }
    }

    var body: some View {
        Button {
            if !passengerVM.isLoggedIn {
                // điều hướng tới màn login, tuỳ enum state của mày
                appRouter.state = .login(source: .myBookings)
            } else {
               
            }
        } label: {
            HStack(spacing: 12) {
                // avatar / icon user
                Image(passengerVM.userAvatarName)
                    .resizable()
                    .scaledToFill()
                    .frame(width: 32, height: 32)
                    .clipShape(Circle())

                Text(titleText)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.white)
                    .lineLimit(2)
                    .multilineTextAlignment(.leading)

                Spacer(minLength: 0)

                Image("navi_login")      // icon mũi tên / login
                    .resizable()
                    .frame(width: 16, height: 16)
            }
            .padding(.horizontal, UI.hPad)
            .frame(maxWidth: .infinity, minHeight: UI.height, maxHeight: UI.height)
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
                .cornerRadius(UI.radius)
            )
            .shadow(color: Color.black.opacity(0.10),
                    radius: 8, x: 0, y: 4)
        }
        .buttonStyle(.plain)
    }
}
