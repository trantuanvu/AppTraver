//
//  LogoutConfirmSheet.swift
//  Eluxia
//
//  Created by admin on 28/12/25.
//

import SwiftUI

struct LogoutConfirmSheet: View {

    @Binding var isPresented: Bool
    var onConfirm: () -> Void

    var body: some View {
        Group {
            if isPresented {
                ZStack {
                    Color.black.opacity(0.65)
                        .ignoresSafeArea()

                    VStack(spacing: 12) {
                        Text("Log out")
                            .font(.system(size: 18, weight: .semibold))

                        Text("Are you sure want to log out?")
                            .font(.system(size: 14))
                            .foregroundColor(Color(hex: "#71717A"))

                        HStack(spacing: 12) {
                            Button("Cancel") {
                                isPresented = false
                            }
                            .font(.system(size: 16,weight: .semibold))
                            .frame(maxWidth: .infinity, minHeight: 40)
                            .foregroundColor(Color(hex: "#3A6BB2"))
                            .overlay(
                                RoundedRectangle(cornerRadius: 10)
                                    .stroke(Color(hex: "#3A6BB2"))
                            )

                            Button("Confirm") {
                                onConfirm()
                            }
                            .font(.system(size: 16,weight: .semibold))
                            .frame(maxWidth: .infinity, minHeight: 40)
                            .background(Color(hex: "#3A6BB2"))
                            .foregroundColor(.white)
                            .cornerRadius(10)
                        }
                    }
                    .padding(16)
                    .frame(maxWidth: 320)
                    .background(Color.white)
                    .cornerRadius(12)
                }
                .transition(.opacity)
                .zIndex(9999)
            }
        }
    }
}
