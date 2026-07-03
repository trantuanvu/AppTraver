//
//  TicketShapeMultiNotch.swift
//  Eluxia
//
//  Created by admin on 4/2/26.
//

import SwiftUI

//struct TicketShapeMultiNotch: Shape {
//    let cutYs: [CGFloat]
//    let notchRadius: CGFloat = 12
//
//    func path(in rect: CGRect) -> Path {
//        var path = Path()
//
//        path.move(to: CGPoint(x: 0, y: 0))
//
//        for y in cutYs.sorted() {
//            path.addLine(to: CGPoint(x: 0, y: y - notchRadius))
//            path.addArc(
//                center: CGPoint(x: 0, y: y),
//                radius: notchRadius,
//                startAngle: .degrees(-90),
//                endAngle: .degrees(90),
//                clockwise: true
//            )
//        }
//
//        path.addLine(to: CGPoint(x: 0, y: rect.height))
//        path.addLine(to: CGPoint(x: rect.width, y: rect.height))
//
//        for y in cutYs.sorted(by: >) {
//            path.addLine(to: CGPoint(x: rect.width, y: y + notchRadius))
//            path.addArc(
//                center: CGPoint(x: rect.width, y: y),
//                radius: notchRadius,
//                startAngle: .degrees(90),
//                endAngle: .degrees(-90),
//                clockwise: true
//            )
//        }
//
//        path.addLine(to: CGPoint(x: rect.width, y: 0))
//        path.closeSubpath()
//
//        return path
//    }
//}
//


struct TicketShapeMultiNotch: Shape {
    var cutYs: [CGFloat]
    let notchRadius: CGFloat = 12

    func path(in rect: CGRect) -> Path {
        var path = Path()

        let cuts = cutYs
            .filter { $0 > notchRadius && $0 < rect.height - notchRadius }
            .sorted()

        path.move(to: .zero)

        // LEFT
        for y in cuts {
            path.addLine(to: CGPoint(x: 0, y: y - notchRadius))
            path.addArc(
                center: CGPoint(x: 0, y: y),
                radius: notchRadius,
                startAngle: .degrees(-90),
                endAngle: .degrees(90),
                clockwise: true
            )
        }

        path.addLine(to: CGPoint(x: 0, y: rect.height))
        path.addLine(to: CGPoint(x: rect.width, y: rect.height))

        // RIGHT
        for y in cuts.reversed() {
            path.addLine(to: CGPoint(x: rect.width, y: y + notchRadius))
            path.addArc(
                center: CGPoint(x: rect.width, y: y),
                radius: notchRadius,
                startAngle: .degrees(90),
                endAngle: .degrees(-90),
                clockwise: true
            )
        }

        path.addLine(to: CGPoint(x: rect.width, y: 0))
        path.closeSubpath()

        return path
    }

    var animatableData: AnimatablePair<CGFloat, CGFloat> {
        AnimatablePair(
            cutYs.first ?? 0,
            cutYs.last ?? 0
        )
    }
}
