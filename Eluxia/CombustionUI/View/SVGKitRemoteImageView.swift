//
//  SVGKitRemoteImageView.swift
//  Eluxia
//
//  Created by admin on 21/11/25.
//

import SwiftUI

#if canImport(SVGKit)
import SVGKit
#endif

#if canImport(SVGKit)
struct SVGKitRemoteImageView: UIViewRepresentable {
    let url: URL

    func makeUIView(context: Context) -> SVGKFastImageView {
        let view = SVGKFastImageView()
        view.contentMode = .scaleAspectFit
        loadImage(into: view)
        return view
    }

    func updateUIView(_ uiView: SVGKFastImageView, context: Context) {
        loadImage(into: uiView)
    }

    private func loadImage(into view: SVGKFastImageView) {
        DispatchQueue.global(qos: .userInitiated).async {
            guard let data = try? Data(contentsOf: url),
                  let svgImage = SVGKImage(data: data) else {
                print("❌ SVGKit load failed:", url.absoluteString)
                return
            }
            DispatchQueue.main.async {
                view.image = svgImage
            }
        }
    }
}
#endif
