//
//  LeavePaymentConfirmSheet.swift
//  Eluxia
//
//  Created by admin on 13/1/26.
//


import SwiftUI

struct LeavePaymentConfirmSheet: View {
    @Binding var isPresented: Bool
    var onBackToEdit: () -> Void
    var onStayOnPayment: () -> Void

    private let titleText = "Leave payment page?"
    private let subtitleText =
    """
    You are leaving the payment page.
    You can edit passenger information and return to payment later.
    """

    var body: some View {
        if isPresented {
            ZStack {
                // Dim background
                Color.black.opacity(0.75)
                    .ignoresSafeArea()
                    .onTapGesture { } // block dismiss

                // Alert container
                VStack(spacing: 16) {
                    // Title
                    Text(titleText)
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundColor(Color(hex: "#111827"))
                        .multilineTextAlignment(.center)
                        .padding(.top, 12)

                    // Subtitle
                    Text(subtitleText)
                        .font(.system(size: 14))
                        .foregroundColor(Color(hex: "#6B7280"))
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 20)

                    // Buttons
                    HStack(spacing: 12) {

                        // Back to Edit (secondary)
                        Button {
                            withAnimation(.easeInOut) {
                                isPresented = false
                            }
                            onBackToEdit()
                        } label: {
                            Text("Back to Edit")
                                .font(.system(size: 15, weight: .semibold))
                                .foregroundColor(Color(hex: "#3A6BB2"))
                                .frame(height: 40)
                                .frame(maxWidth: .infinity)
                                .background(Color.white)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12)
                                        .stroke(Color(hex: "#3A6BB2"), lineWidth: 1)
                                )
                                .cornerRadius(12)
                        }

                        // Stay on Payment (primary)
                        Button {
                            withAnimation(.easeInOut) {
                                isPresented = false
                            }
                            onStayOnPayment()
                        } label: {
                            Text("Stay on Payment")
                                .font(.system(size: 15, weight: .semibold))
                                .foregroundColor(.white)
                                .frame(height: 44)
                                .frame(maxWidth: .infinity)
                                .background(Color(hex: "#3A6BB2"))
                                .cornerRadius(12)
                        }
                    }
                    .padding(.horizontal, 24)
                    .padding(.bottom, 14)
                }
                .background(Color.white)
                .cornerRadius(18)
                .shadow(color: Color.black.opacity(0.2), radius: 20, x: 0, y: 8)
                .frame(maxWidth: 350)
                .transition(.opacity.combined(with: .scale(scale: 0.96)))
            }
            .zIndex(10001)
        }
    }
}
