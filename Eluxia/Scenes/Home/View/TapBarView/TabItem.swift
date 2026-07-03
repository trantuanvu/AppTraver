//
//  TabItem.swift
//  Eluxia
//
//  Created by admin on 27/8/25.
//

import Foundation
import SwiftUI

struct TabItem: View {
    var tint: Color
    var inactiveTint: Color
   // var tab: Tab
    var tab: AppTab
    var animation: Namespace.ID
  //  @Binding var activeTab: Tab
    @Binding var activeTab: AppTab
    @Binding var position: CGPoint
    
    /// Each Tab Item Position on the Screen
    @State private var tabPosition:CGPoint = .zero
    
//    var body: some View {
//        VStack(spacing: 12){
//            Image(activeTab == tab ? tab.systemImage_active: tab.systemImage)
//               // .font(.title2)
//              //  .foregroundColor(activeTab == tab ? .white: inactiveTint)
//            ///Increasing Size for the active tab
//                .resizable()
//                .frame(width: activeTab == tab ? 26 : 22,height:  activeTab == tab ? 26: 22)
//                .scaledToFit()
//            // BỎ hiệu ứng circle + matchedGeometryEffect
////                .background{
////                    if activeTab == tab {
////                        Circle()
////
////                            .fill(LinearGradient(
////                                gradient: Gradient(colors: [
////                                    Color(hex: "#A9D3FF"),
////                                    Color(hex: "#4FAFE8"),
////                                   // Color(hex: "#ED727D")
////                                ]),
////                                startPoint: .top,
////                                endPoint: .bottom
////                            ))
////                            .matchedGeometryEffect(id: "ACTIVETAB", in: animation)
////                            .frame(width: 48,height: 48)
////                    }
////                }
//            
//            if activeTab == tab {
//                Text(tab.rawValue)
//                    .font(.system(size: 14))
//                    .fontWeight(.semibold)
//                    .foregroundColor(Color(hex:"#4FAFE8"))
//                    .multilineTextAlignment(.center)
//                    .lineLimit(1)
//                    .padding(.top, 5)
//                  
//            }
//        
//        }
//        //.padding(35)
//       // .frame(width: .infinity)
//        .padding(.horizontal, 12)
//        .padding(.vertical, 6)
//        .contentShape(Rectangle())
//        .viewPosition(completion: { rect in
//            tabPosition.x = rect.midX
//            /// Updating Active Tab Position
//            if activeTab == tab {
//                position.x = rect.midX
//            }
//        })
//        .onTapGesture {
//            activeTab = tab
//            withAnimation(.interactiveSpring(response: 0.6, dampingFraction: 0.7, blendDuration: 0.7)){
//                position .x = tabPosition.x
//            }
//        }
//    }
    
    var body: some View {
        VStack(spacing: 4) {
            
            Image(activeTab == tab ? tab.systemImage_active : tab.systemImage)
                .resizable()
                .scaledToFit()
                .frame(width: 24, height: 24) // FIX: không nhảy size
            
            Text(tab.rawValue)
                .font(.system(size: 12))
                .fontWeight(activeTab == tab ? .medium : .medium)
                .foregroundColor(
                    activeTab == tab
                    ? Color(hex:"#3F95DB")
                    : Color(hex: "#9CA3AF")
                )
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 6)
        .contentShape(Rectangle())
        .onTapGesture {
            withAnimation(.easeInOut(duration: 0.2)) {
                activeTab = tab
            }
        }
    }
}

