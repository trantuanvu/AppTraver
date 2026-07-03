//
//  SectionCard.swift
//  Eluxia
//
//  Created by admin on 16/9/25.
//

import SwiftUI


struct SectionCard<Content: View>: View {
    let content: () -> Content
    init(@ViewBuilder content: @escaping () -> Content) { self.content = content }
    
    var body: some View {
        VStack(spacing: 8) {
            content()
        }
        .padding(12)
        .frame(maxWidth: UIScreen.main.bounds.width * 0.90) // bóp lại 95% màn hình
        .background(Color.white)
        .cornerRadius(8)
        .shadow(color: Color.black.opacity(0.02), radius: 2, x: 0, y: 1)
        .frame(maxWidth: .infinity) // để canh giữa
    }
}

