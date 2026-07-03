//
//  TicketContainer.swift
//  Eluxia
//
//  Created by admin on 4/2/26.
//

import SwiftUI


struct TicketContainer<Content: View>: View {

    /// vị trí xé (0.0 → 1.0)
    let tearRatios: [CGFloat]
    let content: Content

    private let cornerRadius: CGFloat = 16
    private let notchRadius: CGFloat = 12

    init(
        tearRatios: [CGFloat],
        @ViewBuilder content: () -> Content
    ) {
        self.tearRatios = tearRatios
        self.content = content()
    }

    var body: some View {
        GeometryReader { geo in
            ZStack {
                // 1️⃣ NỀN VÉ
                RoundedRectangle(cornerRadius: cornerRadius)
                    .fill(
                        LinearGradient(
                            colors: [Color.white, Color(hex: "#F7F8FC")],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .shadow(color: .black.opacity(0.08), radius: 10, y: 4)

                // 2️⃣ NOTCH + DASHED
                ForEach(tearRatios, id: \.self) { ratio in
                    let y = geo.size.height * ratio

                    // notch trái
                    Circle()
                        .fill(Color(hex: "#F7F8FC"))
                        .frame(width: notchRadius * 2, height: notchRadius * 2)
                        .position(x: 0, y: y)

                    // notch phải
                    Circle()
                        .fill(Color(hex: "#F7F8FC"))
                        .frame(width: notchRadius * 2, height: notchRadius * 2)
                        .position(x: geo.size.width, y: y)

                    // dashed line
                    DashedDivider()
                        .stroke(style: StrokeStyle(lineWidth: 1, dash: [6]))
                        .foregroundColor(.gray.opacity(0.5))
                        .frame(height: 1)
                        .position(x: geo.size.width / 2, y: y)
                }

                // 3️⃣ CONTENT
                content
                    .padding(.horizontal, 16)
                    .padding(.vertical, 12)
            }
        }
    }
}
