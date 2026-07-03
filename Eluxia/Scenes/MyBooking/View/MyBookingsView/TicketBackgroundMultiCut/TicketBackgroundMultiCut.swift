//
//  TicketBackgroundMultiCut.swift
//  Eluxia
//
//  Created by admin on 4/2/26.
//

import SwiftUI

//struct TicketBackgroundMultiCut: View {
//    let cutYs: [CGFloat]
//    let notchRadius: CGFloat = 12
//
//    var body: some View {
//        GeometryReader { geo in
//            ZStack {
//                // Nền chính
//                RoundedRectangle(cornerRadius: 16)
//                    .fill(
//                        LinearGradient(
//                            colors: [Color.white, Color(hex: "#F7F8FC")],
//                            startPoint: .top,
//                            endPoint: .bottom
//                        )
//                    )
//                    .shadow(color: .black.opacity(0.06), radius: 10, y: 4)
//
//                // NOTCH + DASH cho từng cut
//                ForEach(cutYs, id: \.self) { y in
//                    if y > notchRadius && y < geo.size.height - notchRadius {
//
//                        // Notch trái
//                        Circle()
//                            .fill(Color(hex: "#F7F8FC"))
//                            .frame(width: notchRadius * 2, height: notchRadius * 2)
//                            .position(x: 0, y: y)
//
//                        // Notch phải
//                        Circle()
//                            .fill(Color(hex: "#F7F8FC"))
//                            .frame(width: notchRadius * 2, height: notchRadius * 2)
//                            .position(x: geo.size.width, y: y)
//
//                        // Dash line
//                        DashedDivider()
//                            .stroke(style: StrokeStyle(lineWidth: 1, dash: [6]))
//                            .foregroundColor(Color(hex: "#E2E4F0"))
//                            .frame(height: 1)
//                            .position(x: geo.size.width / 2, y: y)
//                    }
//                }
//
//                // Viền
//                RoundedRectangle(cornerRadius: 16)
//                    .stroke(Color(hex: "#E2E4F0"), lineWidth: 0.8)
//            }
//        }
//    }
//}
//
//



struct TicketBackgroundMultiCut: View {
    let cutYs: [CGFloat]
    let notchRadius: CGFloat = 12

    var body: some View {
        GeometryReader { geo in
            ZStack {
                // 🎫 NỀN GIẤY
                RoundedRectangle(cornerRadius: 16)
                    .fill(
                        LinearGradient(
                            colors: [
                                Color.white,
                                Color(hex: "#F7F8FC")
                            ],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    // 🌫 shadow CỰC NHẸ – chỉ để tách nền
                    .shadow(color: .black.opacity(0.04),
                            radius: 6,
                            x: 0,
                            y: 3)

                // ✂️ RÁCH
                ForEach(cutYs, id: \.self) { y in
                    if y > notchRadius && y < geo.size.height - notchRadius {

                        Circle()
                            .frame(width: notchRadius * 2, height: notchRadius * 2)
                            .position(x: 0, y: y)
                            .blendMode(.destinationOut)

                        Circle()
                            .frame(width: notchRadius * 2, height: notchRadius * 2)
                            .position(x: geo.size.width, y: y)
                            .blendMode(.destinationOut)

                        // dashed rất mảnh
                        DashedDivider()
                            .stroke(
                                style: StrokeStyle(
                                    lineWidth: 0.8,
                                    dash: [5]
                                )
                            )
                            .foregroundColor(Color(hex: "#E5E7EB"))
                            .position(x: geo.size.width / 2, y: y)
                    }
                }
            }
            .compositingGroup()
        }
    }
}
