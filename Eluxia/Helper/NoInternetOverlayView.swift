//
//  NoInternetOverlayView.swift
//  Eluxia
//
//  Created by admin on 5/2/26.
//

import SwiftUI

struct NoInternetOverlayView: View {

    let onRetry: () -> Void

    var body: some View {
        VStack(spacing: 24) {
            Spacer()

            Image("wifi")
                .resizable()
                .scaledToFit()
                .frame(width: 160)

            Text("Whoops, network disconnected")
                .font(.system(size: 24, weight: .semibold))
                .foregroundColor(Color(hex: "#10232E"))

            Text("Slow or no internet connection.\nPlease check your internet settings.")
                .font(.system(size: 16, weight: .medium))
                .foregroundColor(Color(hex: "#71717A"))
                .multilineTextAlignment(.center)

            Button("Refresh now") {
                onRetry()
            }
            .font(.system(size: 16, weight: .semibold))
            .foregroundColor(.white)
            .padding(.horizontal, 28)
            .padding(.vertical, 12)
            .background(Color(hex: "#3A6BB2"))
            .cornerRadius(10)

            Spacer()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.white)
        .ignoresSafeArea()
        .zIndex(9999)
    }
}
