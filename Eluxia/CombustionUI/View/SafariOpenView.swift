//
//  SafariOpenView.swift
//  Eluxia
//
//  Created by admin on 11/2/26.
//

import Foundation

import SwiftUI
import SafariServices

struct SafariOpenView: UIViewControllerRepresentable {
    let url: URL

    func makeUIViewController(context: Context) -> SFSafariViewController {
        let config = SFSafariViewController.Configuration()
        config.entersReaderIfAvailable = false

        let vc = SFSafariViewController(url: url, configuration: config)

        // 🔥 FIX ĐEN MÀN HÌNH
        vc.overrideUserInterfaceStyle = .light
      //  vc.modalPresentationStyle = .fullScreen

        return vc
    }

    func updateUIViewController(_ uiViewController: SFSafariViewController, context: Context) {}
}



struct SafariItem: Identifiable {
    let id = UUID()
    let url: URL
}
