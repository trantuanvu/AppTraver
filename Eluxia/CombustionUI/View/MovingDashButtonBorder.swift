//
//  MovingDashButtonBorder.swift
//  Eluxia
//
//  Created by admin on 14/12/25.
//

import SwiftUI

//struct MovingDashButtonBorder: View {
//    let cornerRadius: CGFloat
//    let lineWidth: CGFloat
//    let color: Color
//
//    var body: some View {
//        PhaseAnimator([false, true]) { move in
//            RoundedRectangle(cornerRadius: cornerRadius)
//                .stroke(
//                    color,
//                    style: StrokeStyle(
//                        lineWidth: lineWidth,
//                        lineCap: .round,
//                        lineJoin: .round,
//                        dash: [180, 180],
//                        dashPhase: move ? 180 : -180
//                    )
//                )
//        } animation: { _ in
//            .linear.speed(0.1).repeatForever(autoreverses: false)
//        }
//    }
//}


struct MovingDashButtonBorder: View {
    let cornerRadius: CGFloat
    let lineWidth: CGFloat
    let color: Color

    var body: some View {
        PhaseAnimator([0.0, 1.0]) { phase in
            RoundedRectangle(cornerRadius: cornerRadius)
                .stroke(
                    color,
                    style: StrokeStyle(
                        lineWidth: lineWidth,
                        lineCap: .round,
                        lineJoin: .round,
                        dash: [40, 1000], // 1 dash ngắn, 1 khoảng trống dài
                        dashPhase: phase * -1040
                    )
                )
        } animation: { _ in
            .linear(duration: 5) // chậm, mượt
                .repeatForever(autoreverses: false)
        }
    }
}

