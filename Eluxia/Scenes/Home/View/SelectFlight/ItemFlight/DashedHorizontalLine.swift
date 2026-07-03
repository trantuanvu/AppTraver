//
//  DashedHorizontalLine.swift
//  Eluxia
//
//  Created by admin on 18/9/25.
//

import SwiftUI

struct DashedHorizontalLine: View {
    var body: some View {
        GeometryReader { geo in
            Path { path in
                let midY = geo.size.height / 2
                path.move(to: CGPoint(x: 0, y: midY))
                path.addLine(to: CGPoint(x: geo.size.width, y: midY))
            }
            .stroke(style: StrokeStyle(lineWidth: 1, dash: [6]))
            .foregroundColor(Color(hex: "#D1D5DB"))
        }
    }
}
