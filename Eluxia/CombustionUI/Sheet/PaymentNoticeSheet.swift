//
//  PaymentNoticeSheet.swift
//  KFly
//
//  Created by admin on 11/6/26.
//

import SwiftUI

struct PaymentNoticeSheet: View {

    @Binding var isPresented: Bool

    let title: String
    let subtitle: String

    var body: some View {

        Group {
            if isPresented {

                ZStack {

                    Color.black.opacity(0.45)
                        .ignoresSafeArea()
                        .onTapGesture {
                            withAnimation(.easeInOut) {
                                isPresented = false
                            }
                        }

                    VStack(spacing: 12) {

                        Text(title)
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundColor(Color(hex: "#0F1330"))
                            .multilineTextAlignment(.center)
                            .padding(.top, 16)

                        Text(subtitle)
                            .font(.system(size: 14))
                            .foregroundColor(Color(hex: "#71717A"))
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 16)
                            .padding(.bottom, 20)
                    }
                    .padding(.horizontal, 16)
                    .frame(maxWidth: 350)
                    .background(Color.white)
                    .cornerRadius(6)
                    .overlay(
                        RoundedRectangle(cornerRadius: 6)
                            .stroke(Color(hex: "#D1D5DB"), lineWidth: 1)
                    )
                }
                .zIndex(10001)
            }
        }
    }
}
