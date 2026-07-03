//
//  DisableKeyboardAvoidance.swift
//  Eluxia
//
//  Created by admin on 22/12/25.
//

import Foundation

import SwiftUI

struct DisableKeyboardAvoidance: UIViewControllerRepresentable {

    func makeUIViewController(context: Context) -> UIViewController {
        let vc = UIViewController()
        vc.view.backgroundColor = .clear

        // 🔥 TẮT HẲN keyboard safe area
        vc.additionalSafeAreaInsets = .zero

        if #available(iOS 17.0, *) {
            vc.view.keyboardLayoutGuide.followsUndockedKeyboard = false
        }

        return vc
    }

    func updateUIViewController(_ uiViewController: UIViewController, context: Context) {}
}
