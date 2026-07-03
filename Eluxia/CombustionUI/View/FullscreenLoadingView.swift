

import SwiftUI
import SDWebImageSwiftUI

struct FullscreenLoadingView: View {
    let message: String
    let subtitle: String?

    var body: some View {
        ZStack {
            // Background overlay
            Color.black.opacity(0.7)
                .ignoresSafeArea()

            // Content
            VStack(spacing: 10) {
                loadingView

                VStack(spacing: 4) {
                    Text(message)
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(Color(hex: "#1E293B"))
                        .multilineTextAlignment(.center)
                        .lineLimit(2) 

                    if let subtitle = subtitle {
                        Text(subtitle)
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(Color(hex: "#A1A1AA"))
                            .multilineTextAlignment(.center)
                    }
                }
            }
            .padding(20)
            .frame(
                minWidth: 140,
                idealWidth: 180,
                maxWidth: 220
            )
            .background(Color.white)
            .cornerRadius(16)
            .shadow(color: Color.black.opacity(0.2), radius: 12, x: 0, y: 6)
        }
    }

    // MARK: - Loading View
    @ViewBuilder
    private var loadingView: some View {
        if let path = Bundle.main.path(forResource: "loading_Bagge", ofType: "gif"),
           let data = try? Data(contentsOf: URL(fileURLWithPath: path)) {

            AnimatedImage(data: data)
                .resizable()
                .scaledToFit()
                .frame(width: 50, height: 50)

        } else {
            ProgressView()
                .frame(width: 50, height: 50)
        }
    }
}
