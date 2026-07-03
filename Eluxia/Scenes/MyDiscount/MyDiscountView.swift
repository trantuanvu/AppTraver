//
//  MyDiscountView.swift
//  Eluxia
//
//  Created by admin on 9/4/26.
//

import SwiftUI

struct MyDiscountView: View {

    var body: some View {
        ZStack {
            
            // MARK: - Background Gradient
            LinearGradient(
                colors: [
                    Color(hex: "#FFFFFF"),
                    Color(hex: "#9CB6E4"),
                    Color(hex: "#6FAED9"),
                    Color(hex: "#EBEDF4"),
                    Color(hex: "#3BA6E8")
                ],
                startPoint: .bottom,
                endPoint: .top
            )
            .ignoresSafeArea()

            VStack(spacing: 16) {

                Spacer(minLength: 120)

                // MARK: - Image
                Image("discount_emty")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 253, height: 200)

                // MARK: - Title
                Text("We currently don't have any\navailable discount.")
                    .font(.system(size: 24, weight: .semibold))
                    .foregroundColor(.white)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 24)

                // MARK: - Subtitle
                Text("Please check back later")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(.white.opacity(0.9))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 24)

                Spacer()
            }
            .padding(.top, 40)
        }
    }
}
