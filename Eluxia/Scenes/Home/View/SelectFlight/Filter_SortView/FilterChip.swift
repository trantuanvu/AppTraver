//
//  FilterChip.swift
//  Eluxia
//
//  Created by admin on 17/4/26.
//

import SwiftUI


struct FilterChip: View {
    let title: String
    let isActive: Bool
    var action: () -> Void
    var onClear: (() -> Void)? = nil   // 🔥 NEW

    var body: some View {
        Button(action: {

            
            action()
            
        }) {
            HStack(spacing: 6) {

                Text(title)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(isActive ? .white : Color(hex: "#3A6BB2"))

                if isActive {
                       Image("cancel_filter")
                           .resizable()
                           .frame(width: 16, height: 16)
                           .onTapGesture {
                               onClear?()   // 👉 chỉ icon mới clear
                           }
                   } else {
                       Image("dropdown_filter")
                           .resizable()
                           .frame(width: 16, height: 16)
                   }
            }
            .padding(.horizontal, 12)
            .frame(height: 36)
            .background(isActive ? Color(hex: "#3F95DB") : Color.white)
            .overlay(
                RoundedRectangle(cornerRadius: 8)
                    .stroke(Color(hex: "#3A6BB2"), lineWidth: 1)
            )
            .cornerRadius(8)
            .contentShape(Rectangle())
                   .onTapGesture {
                       action()   // 👉 luôn mở sheet
                   }
        }
    }
}
