//
//  BlurView.swift
//  Eluxia
//
//  Created by admin on 4/9/25.
//

import UIKit
import SwiftUI
// MARK: - BlurView
struct BlurView: UIViewRepresentable {
    var style: UIBlurEffect.Style = .light
    func makeUIView(context: Context) -> UIVisualEffectView {
        UIVisualEffectView(effect: UIBlurEffect(style: style))
    }
    func updateUIView(_ uiView: UIVisualEffectView, context: Context) {
        uiView.effect = UIBlurEffect(style: style)
    }
}
