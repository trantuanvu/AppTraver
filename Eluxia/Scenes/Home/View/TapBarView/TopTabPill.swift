////
////  TopTabPill.swift
////  Eluxia
////
////  Created by admin on 2/3/26.
////
//
//
//
//import SwiftUI
//
//struct TopTabPill: View {
//    let title: String
//    let isActive: Bool
//    let action: () -> Void
//
//    var body: some View {
//        Button(action: action) {
//            Text(title)
//                .font(.system(size: 14, weight: .semibold))
//                .foregroundColor(
//                    isActive
//                    ? Color(hex: "#3F95DB")
//                    : Color(hex: "#0E2633")
//                )
//                .frame(maxWidth: .infinity)
//                .frame(height: 40)
//                .background(
//                    RoundedRectangle(cornerRadius: 20)
//                        .fill(
//                            isActive
//                            ? Color.white
//                            : Color(hex: "#F9FAFB")
//                        )
//                )
//                .overlay(
//                    RoundedRectangle(cornerRadius: 20)
//                        .stroke(
//                            isActive
//                            ? Color(hex: "#3F95DB")
//                            : Color(hex: "#E5E7EB"),
//                            lineWidth: 1
//                        )
//                )
//        }
//    }
//}



import SwiftUI

struct TopTabPill: View {
    let title: String
    let isActive: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(isActive ? Color(hex: "#3F95DB") : Color(hex: "#0E2633"))
                .frame(maxWidth: .infinity)
                .frame(height: 40)
                .background(
                    RoundedRectangle(cornerRadius: 20)
                        .fill(Color.white)   // ✅ nền trùng card
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 20)
                        .stroke(isActive ? Color(hex: "#3F95DB") : Color(hex: "#E5E7EB"), lineWidth: 1)
                )
                // Shadow chỉ khi active
                .shadow(color: isActive ? Color.black.opacity(0.08) : .clear,
                        radius: isActive ? 6 : 0,
                        x: 0,
                        y: isActive ? 4 : 0)
        }
    }
}
