

import SwiftUI

struct TicketPerforationSeparator: View {
    var body: some View {
        HStack(spacing: 0) {
            // Lõi tròn bên trái
            Circle()
                .fill(Color.white) // Same color as card background
                .frame(width: 12, height: 12)
                .overlay(
                    Circle()
                        .stroke(Color(hex: "#E5E7EB"), lineWidth: 1)
                )
                .offset(x: -6)

            // Dashed line in the middle
            Rectangle()
                .foregroundColor(.clear)
                .frame(height: 1)
                .overlay(
                    Capsule()  // Soft edges for the dashed line
                        .stroke(
                            style: StrokeStyle(
                                lineWidth: 1,
                                dash: [4, 4] // Dash pattern for broken line
                            )
                        )
                        .foregroundColor(Color(hex: "#E5E7EB"))
                )

            // Lõi tròn bên phải
            Circle()
                .fill(Color.white)
                .frame(width: 12, height: 12)
                .overlay(
                    Circle()
                        .stroke(Color(hex: "#E5E7EB"), lineWidth: 1)
                )
                .offset(x: 6)
        }
        .padding(.horizontal, -16) // Ensure separator extends across the card
    }
}
