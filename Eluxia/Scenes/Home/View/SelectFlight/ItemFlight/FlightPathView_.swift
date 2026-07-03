//
//  FlightPathView_.swift
//  Eluxia
//
//  Created by admin on 18/9/25.
//

import SwiftUI

struct FlightPathView_: View {
    let stops: String
    let stopDuration: String
    
    var body: some View {
        //4
        VStack(spacing: 3) {
            Text(stops)
                .font(.system(size: 12, weight: .medium))
                .foregroundColor(Color(hex: "#A1A1AA"))
            
            HStack(spacing: 4) {
                Circle()
                    .strokeBorder(Color(hex: "#D1D5DB"), lineWidth: 2)
                    .background(Circle().fill(.black))
                    .frame(width: 12, height: 12)
                
                DashedLine_()
                    .stroke(style: StrokeStyle(lineWidth: 1, dash: [3]))
                    .foregroundColor(Color(hex: "#D1D5DB"))
                    .frame(height: 1)
                
                Image("flight")
                    .resizable()
                    .frame(width: 15, height: 16)
                
                DashedLine_()
                    .stroke(style: StrokeStyle(lineWidth: 1, dash: [3]))
                    .foregroundColor(Color(hex: "#D1D5DB"))
                    .frame(height: 1)
                
                Circle()
                    .strokeBorder(Color(hex: "#D1D5DB"), lineWidth: 2)
                    .background(Circle().fill(.black))
                    .frame(width: 12, height: 12)
            }
            
            Text(stopDuration)
                .font(.system(size: 12, weight: .medium))
                .foregroundColor(Color(hex: "#A1A1AA"))
        }
        .frame(maxWidth: .infinity)
    }
}

struct DashedLine_: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: .zero)
        path.addLine(to: CGPoint(x: rect.width, y: 0))
        return path
    }
}
