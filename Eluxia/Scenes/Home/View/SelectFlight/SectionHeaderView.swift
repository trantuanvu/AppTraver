////
////  SectionHeaderView.swift
////  Eluxia
////
////  Created by admin on 16/9/25.


import SwiftUI

struct SectionHeaderView: View {
    let title: String
    var rightText: String? = nil
    @Binding var isExpanded: Bool
    
    var body: some View {
        HStack {
            Text(title)
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(Color(hex: "#0E2633"))
            
            Spacer()
            
            if let rightText {
                Text(rightText)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(Color(hex: "#0E2633"))
            }
            
            Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
                .foregroundColor(.gray)
        }
        .padding(.vertical, 12)              // 👈 tăng chiều cao vùng bấm
        .contentShape(Rectangle())           // 👈 toàn bộ vùng tappable
        .onTapGesture {
            withAnimation(.easeInOut) {
                isExpanded.toggle()
            }
        }
    }
}
