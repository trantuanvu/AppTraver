//
//  DashedHorizontalAccent.swift
//  Eluxia
//
//  Created by admin on 23/9/25.
//

import SwiftUI

struct DashedHorizontalAccent: View {
    var color: Color = Color(hex: "#3A6BB2")
    var dash: [CGFloat] = [6,4]

    var body: some View {
        GeometryReader { geo in
            Path { path in
                let midY = geo.size.height / 2
                path.move(to: CGPoint(x: 0, y: midY))
                path.addLine(to: CGPoint(x: geo.size.width, y: midY))
            }
            .stroke(style: StrokeStyle(lineWidth: 1, dash: dash))
            .foregroundColor(color)
        }
    }
}
