//
//  View+Extensions.swift
//  Eluxia
//
//  Created by admin on 17/8/25.
//

import Foundation
import SwiftUI
import UIKit
extension View {
    func getRootViewController() -> UIViewController {
        guard let screen = UIApplication.shared.connectedScenes.first as? UIWindowScene else {
            return .init()
        }

        guard let root = screen.windows.first?.rootViewController else {
            return .init()
        }
        

        return root
    }
    
    func getRect() -> CGRect {
        return UIScreen.main.bounds
    }
    
    func cornerRadius(_ radius: CGFloat, corners: UIRectCorner) -> some View {
        clipShape(RoundedCornerBase(radius: radius, corners: corners))
    }
    
    func reportY() -> some View {
            background(
                GeometryReader { geo in
                    Color.clear
                        .preference(
                            key: TicketSectionYKey.self,
                            value: [geo.frame(in: .named("TicketSpace")).maxY]
                        )
                }
            )
        }
    
    func hideKeyboard() {
            UIApplication.shared.sendAction(
                #selector(UIResponder.resignFirstResponder),
                to: nil,
                from: nil,
                for: nil
            )
        }
}
