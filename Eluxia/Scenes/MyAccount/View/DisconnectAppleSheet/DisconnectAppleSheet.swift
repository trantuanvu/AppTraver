//
//  DisconnectAppleSheet.swift
//  Eluxia
//
//  Created by admin on 1/6/26.
//



import SwiftUI

struct DisconnectAppleSheet: View {

    @Binding var isPresented: Bool

    var onDisconnect: () -> Void

    var body: some View {

        Group {

            if isPresented {

                ZStack {

                    Color.black.opacity(0.65)
                        .ignoresSafeArea()

                    VStack(spacing: 16) {

                        Text("Disconnect with Apple?")
                            .font(
                                .system(
                                    size: 18,
                                    weight: .semibold
                                )
                            )
                            .multilineTextAlignment(.center)

                        Text(
"""
Please make sure this account is not linked to the account you used to sign in. Otherwise, you will need to manually enter your email address and password each time you sign in.
"""
                        )
                        .font(.system(size: 14))
                        .foregroundColor(
                            Color(hex: "#71717A")
                        )
                        .multilineTextAlignment(.center)

                        HStack(spacing: 12) {

                            Button {

                                isPresented = false

                            } label: {

                                Text("Back")
                                    .font(
                                        .system(
                                            size: 16,
                                            weight: .semibold
                                        )
                                    )
                                    .frame(
                                        maxWidth: .infinity,
                                        minHeight: 40
                                    )
                                    .foregroundColor(
                                        Color(hex: "#3A6BB2")
                                    )
                                    .overlay(
                                        RoundedRectangle(
                                            cornerRadius: 10
                                        )
                                        .stroke(
                                            Color(hex: "#3A6BB2")
                                        )
                                    )
                            }

                            Button {

                                isPresented = false

                                onDisconnect()

                            } label: {

                                Text("Disconnect")
                                    .font(
                                        .system(
                                            size: 16,
                                            weight: .semibold
                                        )
                                    )
                                    .frame(
                                        maxWidth: .infinity,
                                        minHeight: 40
                                    )
                                    .background(
                                        Color(hex: "#3A6BB2")
                                    )
                                    .foregroundColor(.white)
                                    .cornerRadius(10)
                            }
                        }
                    }
                    .padding(16)
                    .frame(maxWidth: 340)
                    .background(Color.white)
                    .cornerRadius(12)
                }
                .transition(.opacity)
                .zIndex(9999)
            }
        }
    }
}

