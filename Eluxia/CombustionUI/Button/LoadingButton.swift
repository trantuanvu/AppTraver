//
//  LoadingButton.swift
//  Eluxia
//
//  Created by admin on 10/8/25.
//

import SwiftUI

// ----- Reusable loading button -----
// Accepts an async action closure. The button manages the isLoading state.
struct LoadingButton<Label: View>: View {
    @Binding  var isLoading: Bool
    var action: () async -> Void
    var label: () -> Label

    // Visual customization
    var background: Color = .blue
    var disabledBackground: Color = Color(hex: "#A1A1AA")
    var foreground: Color = .white
    var cornerRadius: CGFloat = 12
    var paddingInsets: EdgeInsets = EdgeInsets(top: 12, leading: 16, bottom: 12, trailing: 16)

    var body: some View {
        Button {
            guard !isLoading else { return }
           // isLoading = true
            Task {
                isLoading = true
                await action()
                isLoading = false
                // ensure UI update on main actor
                
                await MainActor.run { isLoading = false }
            }
           
            
        } label: {
            HStack(spacing: 10) {
                if isLoading {
                    CustomSpinner(size: 18, lineWidth: 2.5, color: foreground)
                        .transition(.opacity)
                }
                    // The label can change based on isLoading (see usage)
                    label()
                        .lineLimit(1)
                        .fontWeight(.semibold)
                

              
            }
            .padding(paddingInsets)
            .frame(maxWidth: .infinity)
            .frame(height: 50)
            .foregroundColor(foreground)
           // .background(isLoading ? disabledBackground : background)
            .background( disabledBackground )
            .cornerRadius(cornerRadius)
           // .opacity(isLoading ? 0.95 : 1.0)
           // .disabled(isLoading)
            
        }
        .disabled(isLoading)
       // .accessibilityLabel(isLoading ? "Signing in, please wait" : "Sign in")
    }
}
struct CustomSpinner: View {
    @State private var isAnimating = false
    var size: CGFloat = 18
    var lineWidth: CGFloat = 2.5
    var color: Color = .white
    var speed: Double = 0.8

    var body: some View {
        Circle()
            .trim(from: 0.15, to: 1.0)                // gives the "gap" typical of spinners
            .stroke(color, style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
            .frame(width: size, height: size)
            .rotationEffect(.degrees(isAnimating ? 360 : 0))
            .onAppear { isAnimating = true }
            .animation(.linear(duration: speed).repeatForever(autoreverses: false), value: isAnimating)
    }
}



#Preview {
    //OTPView()
}
