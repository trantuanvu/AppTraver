

import SwiftUI

struct ValidationPopupView: View {
    let message: String
    var onDismiss: (() -> Void)? = nil

    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "exclamationmark.triangle.fill")
                .font(.system(size: 28, weight: .bold))
                .foregroundColor(Color(hex: "#FFB020"))

            Text(message)
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(Color(hex: "#0F1330"))
                .multilineTextAlignment(.center)
                .padding(.horizontal, 16)

            // ✅ Nút OK: hit-area to, dễ bấm, có haptic + hiệu ứng nhấn
            Button(action: {
                UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                onDismiss?()
            }) {
                Text("OK")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity, minHeight: 48) // ⬆️ 48pt theo HIG
                    .contentShape(Rectangle())                 // ✅ mở rộng vùng bấm
            }
            .buttonStyle(PressableFillButtonStyle(
                fill: Color(hex: "#3A6BB2"),
                cornerRadius: 12
            ))
            .accessibilityLabel("OK")
            .accessibilityAddTraits(.isButton)
            .keyboardShortcut(.defaultAction) // ⌘↩ / Return (nếu có bàn phím)
        }
        .padding(.vertical, 22)
        .padding(.horizontal, 20)
        .frame(width: 300)
        .background(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(Color.white)
        )
        .shadow(color: .black.opacity(0.15), radius: 10, x: 0, y: 6)
        .contentShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
        .allowsHitTesting(true) // ✅ chắc chắn nhận chạm
    }
}

/// Nút fill có hiệu ứng nhấn (scale nhẹ) → cảm giác bấm “ăn” hơn
private struct PressableFillButtonStyle: ButtonStyle {
    let fill: Color
    let cornerRadius: CGFloat

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .background(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .fill(fill)
            )
            .scaleEffect(configuration.isPressed ? 0.98 : 1.0) // hiệu ứng nhấn
            .animation(.spring(response: 0.25, dampingFraction: 0.9), value: configuration.isPressed)
    }
}
