


import SwiftUI

// MARK: - Fancy spinner
struct NiceSpinner: View {
    @State private var rotate = false
    var size: CGFloat = 36
    var lineWidth: CGFloat = 4

    var body: some View {
        ZStack {
            Circle()
                .stroke(Color.black.opacity(0.08), lineWidth: lineWidth)

            // Vòng cung phát sáng
            Circle()
                .trim(from: 0.18, to: 0.98)
                .stroke(
                    AngularGradient(
                        gradient: Gradient(colors: [
                            Color(hex: "#3A6BB2"),
                            Color(hex: "#7A85B9"),
                            Color(hex: "#3A6BB2")
                        ]),
                        center: .center
                    ),
                    style: StrokeStyle(lineWidth: lineWidth, lineCap: .round)
                )
                .shadow(color: Color(hex: "#FF98B2").opacity(0.45), radius: 4, x: 0, y: 0)
                .rotationEffect(.degrees(rotate ? 360 : 0))
                .animation(.linear(duration: 0.9).repeatForever(autoreverses: false), value: rotate)
        }
        .frame(width: size, height: size)
        .onAppear { rotate = true }
    }
}

// MARK: - Loading overlay “hug”

//
//struct LoadingOverlay: View {
//    var title: String = "Loading..."
//    var subTitle: String? = nil
//    var dimOpacity: Double = 0.18
//    var cardPadding: EdgeInsets = .init(top: 14, leading: 18, bottom: 14, trailing: 18)
//
//    var body: some View {
//        ZStack {
//            // Dim nền
//            Color.black.opacity(dimOpacity)
//                .ignoresSafeArea()
//                .transition(.opacity)
//
//            // Card trung tâm
//            VStack(spacing: 10) {
//                NiceSpinner(size: 36, lineWidth: 4)
//
//                VStack(spacing: 2) {
//                    Text(title)
//                        .font(.system(size: 14, weight: .semibold))
//                        .foregroundColor(Color(hex: "#0F1330"))
//
//                    if let sub = subTitle {
//                        Text(sub)
//                            .font(.system(size: 12, weight: .regular))
//                            .foregroundColor(Color(hex: "#6B7280"))
//                    }
//                }
//            }
//            .padding(cardPadding)
//            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
//            .shadow(color: Color.black.opacity(0.15), radius: 12, x: 0, y: 6)
//            .transition(.scale.combined(with: .opacity))
//        }
//        // animation vào/ra overlay
//        .animation(.easeInOut(duration: 0.2), value: UUID())
//    }
//}


struct LoadingOverlay: View {
    var title: String = "Loading..."
    var subTitle: String? = nil
    var dimOpacity: Double = 0.18
    var cardPadding: EdgeInsets = .init(top: 14, leading: 18, bottom: 14, trailing: 18)

    var body: some View {
        ZStack {
            // Dim nền: PHỦ FULL
            Color.black.opacity(dimOpacity)
                .ignoresSafeArea(.container, edges: .all)

            // Card trung tâm
            VStack(spacing: 10) {
                NiceSpinner(size: 36, lineWidth: 4)

                VStack(spacing: 2) {
                    Text(title)
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(Color(hex: "#0F1330"))

                    if let sub = subTitle {
                        Text(sub)
                            .font(.system(size: 12, weight: .regular))
                            .foregroundColor(Color(hex: "#6B7280"))
                    }
                }
            }
            .padding(cardPadding)
            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
            .shadow(color: Color.black.opacity(0.15), radius: 12, x: 0, y: 6)
        }
        // BẮT BUỘC: ép full khung & chặn hit
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
        .contentShape(Rectangle())
        .transition(.opacity.combined(with: .scale))
        .animation(.easeInOut(duration: 0.2), value: UUID())
        .zIndex(9999) // nằm trên hết
    }
}
