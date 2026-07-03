

import SwiftUI

struct PriceUpdatedSheet: View {
    // MARK: - Inputs
    @Binding var isPresented: Bool

    /// Giá cũ (đã format, vd: "$156.93")
    let previousPriceText: String

    /// Mức chênh lệch (vd: "+$16.81" hoặc "-$10.00")
    let priceDiffText: String

    /// Giá mới (vd: "$173.74")
    let newPriceText: String

    /// Bấm "Continue with New price"
    var onConfirmNewPrice: () -> Void

    /// Bấm "Back to Flight selection"
    var onBackToSelection: () -> Void

    // MARK: - Derived logic
    /// Dựa vào dấu của priceDiffText:
    /// - nếu > 0  => "Price decreased"
    /// - nếu < 0  => "Price increased"
    private var priceChangeTitle: String {
        let trimmed = priceDiffText.trimmingCharacters(in: .whitespaces)
        let isNegative = trimmed.hasPrefix("-") || trimmed.hasPrefix("−")
        // priceDiffText > 0  => decreased
        // priceDiffText < 0  => increased
      // return isNegative ? "Price increased" : "Price decreased"
        return isNegative ? "Price decreased" : "Price increased"
    }

    var body: some View {
        Group {
            if isPresented {
                ZStack {
                    // Nền mờ
                    Color.black.opacity(0.65)
                        .ignoresSafeArea()
                        .onTapGesture { } // khóa tap nền

                    // Card trắng giữa màn
                    VStack(alignment: .leading, spacing: 16) {
                        // Title
                        Text("Price has been updated by the airline")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundColor(Color(hex: "#1E293B"))
                            .multilineTextAlignment(.leading)
                            .padding(.top, 20)

                        // Previous + increased/decreased
                        VStack(spacing: 8) {
                            HStack {
                                Text("Previous price")
                                    .font(.system(size: 14,weight: .medium))
                                    .foregroundColor(Color(hex: "#0F1330"))

                                Spacer()

                                Text(previousPriceText)
                                    .font(.system(size: 16, weight: .medium))
                                    .foregroundColor(Color(hex: "#1E293B"))
                                    .strikethrough()
                            }

                            HStack {
                                // ✅ Đã đổi sang dùng priceChangeTitle
                                Text(priceChangeTitle)
                                    .font(.system(size: 14,weight: .medium))
                                    .foregroundColor(Color(hex: "#F59E0B"))

                                Spacer()

                                Text(priceDiffText)
                                    .font(.system(size: 16, weight: .medium))
                                    .foregroundColor(Color(hex: "#F59E0B"))
                            }
                        }

                        // Divider (dashed)
                        Rectangle()
                            .stroke(
                                Color(hex: "#B4A4CB"),
                                style: StrokeStyle(lineWidth: 1, dash: [4, 3])
                            )
                            .frame(height: 1)

                        // New price
                        HStack {
                            Text("New price")
                                .font(.system(size: 18, weight: .semibold))
                                .foregroundColor(Color(hex: "#1E293B"))

                            Spacer()

                            Text(newPriceText)
                                .font(.system(size: 24, weight: .semibold))
                                .foregroundColor(Color(hex: "#0F1330"))
                        }

                        // Info box
                        HStack(alignment: .center, spacing: 12) {
                            Image("warning_ recalculateFee")
                                .resizable()
                                .scaledToFit()
                                .frame(width: 16, height: 16)
                                .frame(minHeight: 16)

                            VStack(alignment: .leading, spacing: 4) {
                                Text("The price for this ticket has just changed from \(previousPriceText) to \(newPriceText)")
                                    .font(.system(size: 16, weight: .medium))
                                    .foregroundColor(Color(hex: "#1E293B"))
                                    .fixedSize(horizontal: false, vertical: true)

                                Text("Airfares change frequently. Your fare will only be locked in when payment is made.")
                                    .font(.system(size: 14, weight: .regular))
                                    .foregroundColor(Color(hex: "#1E293B"))
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                        }
                        .padding(12)
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(Color(hex: "#D1D5DB"), lineWidth: 1)
                        )
                        .cornerRadius(8)

                        // Buttons
                        VStack(spacing: 12) {
                            // Primary
                            Button {
                                onConfirmNewPrice()
                                withAnimation(.easeInOut) {
                                    isPresented = false
                                }
                            } label: {
                                Text("Continue with New price")
                                    .foregroundColor(.white)
                                    .font(.system(size: 16, weight: .semibold))
                                    .frame(maxWidth: .infinity, minHeight: 40)
                                    .background(Color(hex: "#3A6BB2"))
                                    .cornerRadius(12)
                            }

                            // Secondary
                            Button {
                                onBackToSelection()
                                withAnimation(.easeInOut) {
                                    isPresented = false
                                }
                            } label: {
                                Text("Back to Flight selection")
                                    .foregroundColor(Color(hex: "#3A6BB2"))
                                    .font(.system(size: 16, weight: .semibold))
                                    .frame(maxWidth: .infinity, minHeight: 40)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 12)
                                            .stroke(Color(hex: "#3A6BB2"), lineWidth: 1)
                                    )
                            }
                        }
                        .padding(.bottom, 20)
                    }
                    .padding(.horizontal, 20)
                    .frame(maxWidth: 360)
                    .background(Color.white)
                    .cornerRadius(20)
                    .shadow(color: Color.black.opacity(0.15), radius: 20, x: 0, y: 10)
                    .fixedSize(horizontal: false, vertical: true)
                }
                .zIndex(10001)
                .transition(.opacity)
                .animation(.easeInOut, value: isPresented)
            }
        }
    }
}
