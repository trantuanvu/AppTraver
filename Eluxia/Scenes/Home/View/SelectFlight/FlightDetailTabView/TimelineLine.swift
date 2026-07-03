//
//  TimelineLine.swift
//  Eluxia
//
//  Created by admin on 20/9/25.
//

import SwiftUI

struct TimelineLine: View {
    @State private var lineHeight: CGFloat = 0
    
    var body: some View {
        GeometryReader { geo in
            Rectangle()
                .fill(Color(hex: "#56699D"))
                .frame(width: 2, height: lineHeight)
                .frame(maxWidth: .infinity, alignment: .center) // 👉 luôn canh giữa
                .onAppear {
                    withAnimation(.easeInOut(duration: 0.8)) {
                        lineHeight = geo.size.height
                    }
                }
        }
    }
}
