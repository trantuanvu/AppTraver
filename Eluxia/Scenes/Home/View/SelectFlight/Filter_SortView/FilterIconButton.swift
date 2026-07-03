//
//  FilterIconButton.swift
//  Eluxia
//
//  Created by admin on 17/4/26.
//

import SwiftUI

struct FilterIconButton: View {
    let count: Int
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {

                Image("filter")
                    .resizable()
                    .frame(width: 16, height: 16)

                if count > 0 {
                    Text("\(count)")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(Color(hex: "#3A6BB2"))
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(Color.white)
                        .clipShape(Capsule())
                }
            }
            .padding(.horizontal, 10)
            .frame(height: 36)
            .background(count > 0 ? Color(hex: "#3F95DB") : Color.white)
            .overlay(
                RoundedRectangle(cornerRadius: 8)
                    .stroke(Color(hex: "#3A6BB2"), lineWidth: 1)
            )
            .cornerRadius(8)
        }
    }
}
