//
//  DashedDivider.swift
//  Eluxia
//
//  Created by admin on 22/9/25.
//




import SwiftUI

struct DashedDividerPriceDetails: View {
    var color: Color = Color(hex: "#B4A4CB")
    var dash: [CGFloat] = [4, 4]  // độ dài nét - khoảng cách
    
    var body: some View {
        GeometryReader { geometry in
            Path { path in
                path.move(to: .zero)
                path.addLine(to: CGPoint(x: geometry.size.width, y: 0))
            }
            .stroke(style: StrokeStyle(lineWidth: 1, dash: dash))
            .foregroundColor(color)
        }
        .frame(height: 1)
    }
}
