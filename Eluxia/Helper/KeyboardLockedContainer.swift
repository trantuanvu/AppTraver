//
//  KeyboardLockedContainer.swift
//  Eluxia
//
//  Created by admin on 22/12/25.
//

import Foundation


import SwiftUI

struct KeyboardLockedContainer<Content: View>: UIViewControllerRepresentable {

    let content: Content

    init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    func makeUIViewController(context: Context) -> UIViewController {
        let vc = UIHostingController(rootView: content)
        vc.view.backgroundColor = .clear
        vc.additionalSafeAreaInsets = .zero
        return vc
    }

    func updateUIViewController(_ uiViewController: UIViewController, context: Context) {}
}
