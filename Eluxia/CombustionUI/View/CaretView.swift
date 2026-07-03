//
//  CaretView.swift
//  Eluxia
//
//  Created by admin on 6/1/26.
//
import SwiftUI
import Foundation

struct CaretView: View {
    @State private var visible = true

    var body: some View {
        Rectangle()
            .fill(Color.primary)
            .frame(width: 2, height: 24)
            .opacity(visible ? 1 : 0)
            .onAppear {
                withAnimation(
                    .easeInOut(duration: 0.8)
                    .repeatForever()
                ) {
                    visible.toggle()
                }
            }
    }
}
