//
//  SafeLogoView.swift
//  Eluxia
//
//  Created by admin on 8/11/25.
//

import SDWebImage
import SDWebImageSwiftUI
import SwiftUI



struct SafeLogoView: View {
    let urlString: String?
    let size: CGSize
    let placeholderName: String = "airline_logo_placeholder"

    var body: some View {
        if let u = urlString?.trimmingCharacters(in: .whitespacesAndNewlines).lowercased(),
           let url = URL(string: sanitize(u)),
           u.hasPrefix("http"),
           !u.hasSuffix(".svg") // ⬅️ chặn SVG ở đây
        {
            WebImage(
                url: url,
                context: [.imageThumbnailPixelSize : CGSize(width: size.width * 3, height: size.height * 3)]
            )
//            .placeholder {
//                Image(placeholderName).resizable().scaledToFit()
//            }
            .onFailure { _ in /* giữ placeholder */ }
            .cancelOnDisappear(true)      // ⬅️ quan trọng để giải phóng
            .resizable()
            .scaledToFit()
            .frame(width: size.width, height: size.height)
            .allowsHitTesting(false)
        } else {
            Image(placeholderName)
                .resizable()
                .scaledToFit()
                .frame(width: size.width, height: size.height)
                .allowsHitTesting(false)
        }
    }

    private func sanitize(_ s: String) -> String {
        if s.hasPrefix("//") { return "https:" + s }
        if s.hasPrefix("http://") { return s.replacingOccurrences(of: "http://", with: "https://") }
        return s
    }
}
