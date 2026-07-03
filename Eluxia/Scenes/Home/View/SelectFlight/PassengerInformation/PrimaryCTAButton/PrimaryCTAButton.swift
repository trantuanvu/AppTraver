


import SwiftUI

struct PrimaryCTAButton: View {
    var title: String = "Continue"
    var action: () -> Void
    var backgroundColor: Color = Color(hex: "#3A6BB2")

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(.white)
                .frame(height: 48)
                .frame(maxWidth: .infinity) // fill trong khung kẹp 340
                .background(backgroundColor)
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        }
        .buttonStyle(.plain)
       // .frame(maxWidth: maxWidth) // kẹp chiều rộng như các UI khác
        .shadow(color: Color.black.opacity(0.12), radius: 10, x: 0, y: 6)
        .accessibilityLabel(Text(title))
       // .padding(.horizontal, 16)
    }
}
