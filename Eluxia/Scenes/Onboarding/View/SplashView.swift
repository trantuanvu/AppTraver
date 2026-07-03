//
//  SplashView.swift
//  Eluxia
//
//  Created by admin on 16/8/25.
//

import SwiftUI

struct SplashView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var appear = false
    let onFinish: () -> Void
    
    var body: some View {
        ZStack {
            // Nền LinearGradient
            LinearGradient(
                colors: [
                    Color(hex: "#3A6BB2"),
                    Color(hex: "#44BFFF"),
                   // Color(hex: "345091")
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
            
            VStack {
                Image("eluxiaOnboarding")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 245,height: 327)
                   
               
            }
         
        }
        .task {
            // Kích hoạt animation
            appear = true
            
            // Thời gian hiển thị splash (tùy chỉnh)
            try? await Task.sleep(nanoseconds: 1_600_000_000)
            onFinish()
        }
    }
}


#Preview {
    //SplashView()
}
