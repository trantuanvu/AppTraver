//
//  TopTabItem.swift
//  Eluxia
//
//  Created by admin on 28/8/25.
//

import SwiftUI

struct TopTabItem: View {
    var tab: TabTop
    var tint: Color
    var inactiveTint: Color
    var animation: Namespace.ID
    @Binding var activeTab: TabTop
    @Binding var position: CGPoint
    
    /// Vị trí của từng tab
       @State private var tabPosition: CGPoint = .zero
    
    
    var body: some View {
        VStack(spacing: 6) {
            Image(activeTab == tab ? tab.systemImage_active : tab.systemImage)
                .resizable()
                .scaledToFit()
                .frame(width: 24, height: 24)
               // .foregroundColor(activeTab == tab ? .white : inactiveTint)
            
            Text(tab.rawValue)
                .font(.system(size: 12, weight: .medium))
                .foregroundColor(activeTab == tab ? .white : Color(hex: "#71717A"))
                .lineLimit(1)
        }
        .frame(width: 76, height: 66)
        .background(
            ZStack {
                if activeTab == tab {
                    RoundedRectangle(cornerRadius: 16)
                        .fill(
                            LinearGradient(
                                gradient: Gradient(colors: [
                                    Color(hex: "#3A6BB2"),
                                    Color(hex: "#44BFFF"),
                                    //Color(hex: "#345091")
                                ]),
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .matchedGeometryEffect(id: "TOPTAB", in: animation)
                        .shadow(color: Color.black.opacity(0.12), radius: 6, x: 0, y: 3)
                }
            }
        )
        .contentShape(Rectangle())
        .viewPosition { rect in
                    tabPosition.x = rect.midX
                    if activeTab == tab {
                        position.x = rect.midX
                    }
                }
        
        .onTapGesture {
                    activeTab = tab
                    withAnimation(.interactiveSpring(response: 0.6, dampingFraction: 0.7, blendDuration: 0.7)) {
                        position.x = tabPosition.x
            }
        }
    }
}
