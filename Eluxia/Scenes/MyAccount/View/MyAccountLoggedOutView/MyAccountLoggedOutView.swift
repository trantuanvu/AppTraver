//
//  MyAccountLoggedOutView.swift
//  Eluxia
//
//  Created by admin on 28/12/25.
//

import SwiftUI

struct MyAccountLoggedOutView: View {

    var onSignInTap: () -> Void

    var body: some View {
        VStack(spacing: 20) {

            Image(systemName: "person.crop.circle.fill")
                .resizable()
                .frame(width: 80, height: 80)
                .foregroundColor(.gray)

            Text("Log in now for more convenient")
                .font(.system(size: 18, weight: .semibold))

            Text("Log in to your account to view all bookings and manage your conveniently.")
                .font(.system(size: 14))
                .foregroundColor(Color(hex: "#71717A"))
                .multilineTextAlignment(.center)
                .padding(.horizontal, 8)

            Button {
                onSignInTap()
            } label: {
                Text("Sign in or Sign up")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity,maxHeight: 48)
                    .background(Color(hex: "#F59E0B"))
                    .cornerRadius(12)
            }
            .padding(.top, 8)
        }
        .padding(.horizontal, 12)
    }
}
