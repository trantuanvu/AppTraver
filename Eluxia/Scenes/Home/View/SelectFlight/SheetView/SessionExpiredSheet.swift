


import SwiftUI

struct SessionExpiredSheet: View {
    @Binding var isPresented: Bool
    var onNavigateBackToSelectFlight: (() -> Void)?
    /// Trả về true nếu refresh OK → sheet tự đóng; false → giữ sheet + show lỗi
    var onRefresh: (() async -> Bool)?

    @State private var isLoading = false
    @State private var errorMessage: String?

    var body: some View {
        if isPresented {
            ZStack {
                // Background overlay
                Color.black.opacity(0.45)
                    .ignoresSafeArea()
                    .onTapGesture { }

                VStack(spacing: 16) {

                    VStack(spacing: 12) {

                        Text("Your search has expired")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundColor(Color(hex: "#0F1330"))
                            .multilineTextAlignment(.center)

                        Text("Your selected fares may no longer be valid due to inactivity. Please refresh to get the latest fares.")
                            .font(.system(size: 14))
                            .foregroundColor(Color(hex: "#71717A"))
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 16)

                        if let msg = errorMessage {
                            Text(msg)
                                .font(.system(size: 13))
                                .foregroundColor(.red)
                                .multilineTextAlignment(.center)
                                .padding(.horizontal, 16)
                        }
                    }

                    Button {

                        guard !isLoading else { return }

                        isLoading = true
                        errorMessage = nil

                        onNavigateBackToSelectFlight?()

                        Task {

                            let ok = await onRefresh?() ?? false

                            await MainActor.run {

                                isLoading = false

                                if ok {

                                    withAnimation(.easeInOut) {
                                        isPresented = false
                                    }

                                } else {

                                    errorMessage = "Couldn’t refresh. Please try again."
                                }
                            }
                        }

                    } label: {

                        ZStack {

                            Text(isLoading ? "Refreshing…" : "Refresh now")
                                .foregroundColor(.white)
                                .font(.system(size: 16, weight: .semibold))
                                .frame(maxWidth: .infinity)
                                .frame(height: 50)
                                .background(Color(hex: "#3A6BB2"))
                                .cornerRadius(12)

                            if isLoading {

                                ProgressView()
                                    .progressViewStyle(CircularProgressViewStyle())
                            }
                        }
                    }
                    .disabled(isLoading)
                    .padding(.horizontal, 16)

                }
                .padding(.horizontal, 20)
                .padding(.vertical, 20)
                .frame(maxWidth: 350)
                .padding(.horizontal, 20)
                .padding(.vertical, 16)
                .background(Color.white)
                .cornerRadius(12)
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(Color(hex: "#D1D5DB"), lineWidth: 1)
                )
                .shadow(color: Color.black.opacity(0.1), radius: 10, x: 0, y: 4)
                .padding(.horizontal, 24)
//                .transition(.opacity)
//                .animation(.easeInOut, value: isPresented)
            }
            .zIndex(10001)
        }
    }
}
