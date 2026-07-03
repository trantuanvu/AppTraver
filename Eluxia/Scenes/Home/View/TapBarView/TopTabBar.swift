////
////  TopTabBar.swift
////  Eluxia
////
////  Created by admin on 28/8/25.
////
//
//import SwiftUI
//
//
//struct TopTabBar: View {
//    @Binding var activeTab: TabTop
//    var tabs: [TabTop] = TabTop.allCases   // mặc định là full
//    
//    @Namespace var animation
//    @State private var tabShapePosition: CGPoint = .zero
//    
//    var body: some View {
//        HStack(spacing: 8) {
//            ForEach(tabs, id: \.rawValue) { tab in   // 👈 dùng tabs truyền vào
//                TopTabItem(
//                    tab: tab,
//                    tint: Color(hex: "#B4A4CB"),
//                    inactiveTint: Color(hex: "#B4A4CB").opacity(0.5),
//                    animation: animation,
//                    activeTab: $activeTab,
//                    position: $tabShapePosition
//                )
//                .frame(maxWidth: .infinity)    // 👈 NEW: chia đều bề rộng cho mỗi tab
//            }
//        }
//        .padding(.horizontal, 8)
//        .padding(.vertical, 8)
//        .background(
//            RoundedRectangle(cornerRadius: 16)
//                .fill(Color.white.opacity(0.95))
//                .shadow(color: .black.opacity(0.15), radius: 8, x: 0, y: 4)
//        )
//
//        .animation(.interactiveSpring(response: 0.6,
//                                      dampingFraction: 0.7,
//                                      blendDuration: 0.7),
//                   value: activeTab)
//    }
//}
//



import SwiftUI

struct TopTabBar: View {
    @Binding var activeTab: TabTop
    var tabs: [TabTop]

    var body: some View {
        HStack(spacing: 8) {
            ForEach(tabs, id: \.self) { tab in
                TopTabPill(
                    title: tab.rawValue,
                    isActive: activeTab == tab
                ) {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        activeTab = tab
                    }
                }
            }
        }
        .padding(6)
     
        .background(Color.white)      // ✅ cùng màu với card OneWayView
        .cornerRadius(24)

    }
}
