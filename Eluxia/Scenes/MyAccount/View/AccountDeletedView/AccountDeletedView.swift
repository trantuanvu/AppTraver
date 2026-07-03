//
//  AccountDeletedView.swift
//  KFly
//
//  Created by admin on 13/6/26.
//

import SwiftUI



struct AccountDeletedView: View {

    var onBackHome: (() -> Void)?

    var body: some View {

        ZStack {

            Image("mybooking_bk")
                .resizable()
                .scaledToFill()
                .ignoresSafeArea()

            VStack {

                Spacer()

                Image("rash_account")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 178, height: 200)

                Text("Account Deleted")
                    .font(.system(size: 24, weight: .semibold))
                    .foregroundColor(Color(hex: "#0E2633"))
                    .padding(.top, 24)

                Text("""
Your account and all associated data have been removed from our systems.
We're sad to see you go!
""")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(Color(hex: "#71717A"))
                    .multilineTextAlignment(.center)
                    .padding(.top, 8)
                    .padding(.horizontal, 32)

                Button {

                    onBackHome?()

                } label: {

                    Text("Back to Homepage")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 50)
                }
                .background(
                    Color(hex: "#3A6BB2")
                )
                .cornerRadius(12)
                .padding(.horizontal, 40)
                .padding(.top, 32)

                Spacer()
            }
        }
        .navigationBarHidden(true)
    }
}
