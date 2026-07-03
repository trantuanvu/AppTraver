


import SwiftUI

struct ReusableBannerView<Content: View>: View {
    let imageName: String
    let height: CGFloat
    let cornerRadius: CGFloat
    let content: Content
    let horizontalInset: CGFloat

    init(
        imageName: String,
        height: CGFloat = 240,
        cornerRadius: CGFloat = 24,
        horizontalInset: CGFloat = 16,
        @ViewBuilder content: () -> Content
    ) {
        self.imageName = imageName
        self.height = height
        self.cornerRadius = cornerRadius
        self.horizontalInset = horizontalInset
        self.content = content()
    }

    var body: some View {
        GeometryReader { geo in
            let safeTop = resolveSafeTop(geo)
            // Nén top để header không tụt quá xa (đẹp trên 11 Pro & các máy tai thỏ lớn)
            let headerTop = max(6, safeTop )      // ví dụ: safeTop=44 → headerTop=40
            let addToImage = min(max(safeTop, 0), 24) // ảnh chỉ cộng thêm tối đa 24pt

            ZStack(alignment: .top) {
                // Ảnh nền full-bleed
                Image(imageName)
                    .resizable()
                    .scaledToFill()
                    .frame(width: geo.size.width, height: height + addToImage)
                    .clipped()
                    .clipShape(RoundedCorner(radius: cornerRadius, corners: [.bottomLeft, .bottomRight]))
                    .ignoresSafeArea(edges: .top)

                // Header content nằm dưới safe-area (đã nén)
                
                // ✅ Fade đáy banner về màu pageBG (F7F6FA)
                   VStack {
                       Spacer()
                       LinearGradient(
                           colors: [Color.clear, Color(hex: "#F7F6FA")],
                           startPoint: .top, endPoint: .bottom
                       )
                       .frame(height: 140) // tuỳ chỉnh: 120–160 là đẹp
                       .clipShape(RoundedCorner(radius: cornerRadius, corners: [.bottomLeft, .bottomRight]))
                       .allowsHitTesting(false)
                   }
                   .frame(height: height + addToImage)
                
                content
                    .frame(maxWidth: .infinity, alignment: .top)
                    .padding(.top, headerTop)
                    .padding(.horizontal, horizontalInset)
            }
            .frame(height: height)
        }
        .frame(height: height)
    }
}

// Fallback safe-area top (Geometry → UIKit) cho iOS 13+
private func resolveSafeTop(_ geo: GeometryProxy) -> CGFloat {
    let g = geo.safeAreaInsets.top
    if g > 0 { return g }
    #if canImport(UIKit)
    // iOS 13+ compatible, không dùng API iOS 17
    let top = UIApplication.shared.connectedScenes
        .compactMap { $0 as? UIWindowScene }
        .flatMap { $0.windows }
        .first(where: { $0.isKeyWindow })?.safeAreaInsets.top ?? 0
    return top
    #else
    return 0
    #endif
}


extension ReusableBannerView where Content == AnyView {
    init(
        imageName: String,
        height: CGFloat = 240,
        cornerRadius: CGFloat = 24,
        title: String,
        onBack: @escaping () -> Void,
        horizontalInset: CGFloat = 16
    ) {
        self.init(
            imageName: imageName,
            height: height,
            cornerRadius: cornerRadius,
            horizontalInset: horizontalInset
        ) {
            HStack {
                Button(action: onBack) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 12)
                            .fill(Color(hex: "#F2F3F8").opacity(0.95))
                            .frame(width: 44, height: 44)
                        Image("chevron_left_flight")
                            .resizable()
                            .frame(width: 24, height: 24)
                    }
                }
                .buttonStyle(.plain)
                .contentShape(Rectangle())
                .padding(.leading, 4)             // tăng biên an toàn
                .padding(.vertical, 4) 
                Spacer()

                Text(title)
                    .font(.system(size: 20, weight: .semibold))
                    //.foregroundColor(Color(hex: "#0F1330"))
                    .foregroundColor(Color.white)
                    .lineLimit(1)
                    .minimumScaleFactor(0.9)

                Spacer()

                Color.clear.frame(width: 44, height: 44) // đối xứng
            }
            .eraseToAnyView()
        }
    }
}





extension View {
    func eraseToAnyView() -> AnyView {
        AnyView(self)
    }
}
