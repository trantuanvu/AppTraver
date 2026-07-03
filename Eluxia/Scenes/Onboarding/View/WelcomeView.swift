//
//  WelcomeView.swift
//  Eluxia
//
//  Created by admin on 11/8/25.
//

import SwiftUI

struct WelcomeView: View {
    @State private var scale: CGFloat = 0.8
    @State private var opacity: Double = 0
    @State private var isActive = false
    @EnvironmentObject var appRouter : AppRouter
    var body: some View {

                if isActive {
                    ContentView()
                } else {
                    ZStack {
                                        LinearGradient(
                                            gradient: Gradient(colors: [
                                                Color(hex: "B4A4CB"),
                                                Color(hex: "7A85B9"),
                                                Color(hex: "345091")
                        
                                            ]),
                                            startPoint: .topLeading,
                                            endPoint: .bottomTrailing
                                        )
                            .ignoresSafeArea()
                        
                        VStack {
                            Image("eluxiaOnboarding")
                                .resizable()
                                .scaledToFit()
                                .frame(width: 245,height: 327)
                               
                                .opacity(opacity)
                            
                           
                        }
                    }
                    .onAppear {
                        withAnimation(.easeIn(duration: 1.5)) {
                            opacity = 1.0
                        }
                      
                        DispatchQueue.main.asyncAfter(deadline: .now() + 3.5 ) {
                            withAnimation {
                                isActive = true
                            }
                        }
                       
                    }
                }
            }
    }


#Preview {
    WelcomeView()
}
