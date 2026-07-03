

import SwiftUI

struct FlightBookingFailedSheet: View {
    @Binding var isPresented: Bool
    var onBackToSelectFlight: () -> Void

    // NEW: override tiêu đề/phụ đề đã map từ VM
    var titleOverride: String? = nil
    var subtitleOverride: String? = nil
    var buttonTitle: String = "Back to Flight Selection"

    // Danh sách lỗi chi tiết (field) – tạm chưa dùng
    var errors: [CommonAPIErrorDetails] = []

    private var titleText: String { titleOverride ?? "Unidentified error" }
    private var subtitleText: String {
        subtitleOverride ?? "We’re sorry, this flight cannot be processed right now. Please search again to continue."
    }

    var body: some View {
        Group {
            if isPresented {
                ZStack {
                    // nền mờ
                    Color.black.opacity(0.45)
                        .ignoresSafeArea()
                        .onTapGesture { } // khoá tap nền

                    // CARD TRẮNG Ở GIỮA
                    VStack(spacing: 12) {
                        Text(titleText)
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundColor(Color(hex: "#0F1330"))
                            .multilineTextAlignment(.center)
                            .padding(.top, 16)

                        Text(subtitleText)
                            .font(.system(size: 14))
                            .foregroundColor(Color(hex: "#71717A"))
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 16)

                        // 👉 Nếu sau này có errors, chèn lại block này ở đây, giới hạn maxHeight
                        // if !errors.isEmpty { ... }

                        Button {
                            onBackToSelectFlight()
                            withAnimation(.easeInOut) { isPresented = false }
                        } label: {
                            Text(buttonTitle)
                                .foregroundColor(.white)
                                .font(.system(size: 16, weight: .semibold))
                                .frame(maxWidth: .infinity, minHeight: 40)
                                .background(Color(hex: "#3A6BB2"))
                                .cornerRadius(12)
                        }
                        .padding(.horizontal, 24)
                        .padding(.bottom, 16)
                    }
                    // padding bên trong card
                    .padding(.horizontal, 16)
                    // self-size theo content (không fix height)
                    .frame(maxWidth: 350)
                    .background(Color.white)
                    .cornerRadius(6)
                    .overlay(
                        RoundedRectangle(cornerRadius: 6)
                            .stroke(Color(hex: "#D1D5DB"), lineWidth: 1)
                    )
                    .fixedSize(horizontal: false, vertical: true) // 👈 quan trọng: card tự co theo text
                }
                .zIndex(10001)
                .transition(.opacity)
                .animation(.easeInOut, value: isPresented)
            }
        }
    }

//    private func renderLine(for e: CommonAPIErrorDetails) -> String {
//        let code = (e.code.isEmpty == false) ? "[\(e.code)] " : ""
//        let field = (e.field?.isEmpty == false) ? "\(e.field!): " : ""
//        let msg = e.localizedMessage ?? e.message ?? "Unknown error"
//        return code + field + msg
//    }
    
    private func renderLine(for e: CommonAPIErrorDetails) -> String {

        let code =
            (!(e.code ?? "").isEmpty)
            ? "[\(e.code!)] "
            : ""

        let field =
            (!(e.field ?? "").isEmpty)
            ? "\(e.field!): "
            : ""

        let msg =
            e.localizedMessage ??
            e.message ??
            "Unknown error"

        return code + field + msg
    }
}
