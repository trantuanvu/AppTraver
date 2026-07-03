

import SwiftUI

struct PaymentFailedSheet: View {
    @Binding var isPresented: Bool
    var onRetry: () -> Void
    var onCancel: () -> Void
    
    // Text giống trong design
    private var titleText: String { "Payment failed" }
    private var subtitleText: String { "Would you like to try again with a different payment method?" }
    
    var body: some View {
        Group {
            if isPresented {
                ZStack {
                    // Dim background
                    Color.black.opacity(0.65)
                        .ignoresSafeArea()
                        .onTapGesture { } // khoá tap nền

                    // Alert container
                    VStack(spacing: 16) {
                        // Title
                        Text(titleText)
                            .font(.system(size: 17, weight: .semibold))
                            .foregroundColor(Color(hex: "#111827"))  // gần đen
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
                            // Cancel
                            Button {
                                onCancel()
                                withAnimation(.easeInOut) {
                                    isPresented = false
                                }
                            } label: {
                                Text("Cancel")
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

                            // Retry
                            Button {
                                onRetry()
                                withAnimation(.easeInOut) {
                                    isPresented = false
                                }
                            } label: {
                                Text("Retry")
                                    .font(.system(size: 15, weight: .semibold))
                                    .foregroundColor(.white)
                                    .frame(height: 40)
                                    .frame(maxWidth: .infinity)
                                    .background(Color(hex: "#3A6BB2"))
                                    .cornerRadius(12)
                            }
                        }
                        .padding(.horizontal, 20)
                        .padding(.bottom, 14)
                    }
                    .background(Color.white)
                    .cornerRadius(18)
                    .shadow(color: Color.black.opacity(0.2), radius: 20, x: 0, y: 8)
                    .frame(maxWidth: 280) // gần giống alert trong hình
                }
                .zIndex(10001)
                .transition(.opacity)
            }
        }
    }
}

#if DEBUG
struct PaymentFailedSheet_Previews: PreviewProvider {
    static var previews: some View {
        ZStack {
            Color.gray.opacity(0.2).ignoresSafeArea()
            
            PaymentFailedSheet(
                isPresented: .constant(true),
                onRetry: {
                    print("Retry tapped")
                },
                onCancel: {
                    print("Cancel tapped")
                }
            )
        }
        .previewDevice("iPhone 15 Pro")
    }
}
#endif
