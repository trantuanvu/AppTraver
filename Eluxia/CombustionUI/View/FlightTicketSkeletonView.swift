


import SwiftUI

private enum UI {
    static let hInset: CGFloat = 8
    static let colWidth: CGFloat = 390
   // static let cardHeight: CGFloat = 200
   // static let bannerHeight: CGFloat = 242
    static let headerHeight: CGFloat = 148
    static let infoCardHeight: CGFloat = 56
}

struct FlightTicketSkeletonView: View {
    
    @State private var shimmerPhase: CGFloat = -0.8
    
    var body: some View {
        ZStack {
            
            RoundedRectangle(cornerRadius: 24)
                .fill(Color.white)
                .shadow(color: .black.opacity(0.06), radius: 16, x: 0, y: 8)

            VStack(alignment: .leading, spacing: 12) {
                
                // ROW 1: airline + price
                HStack {
                    skeletonLine(width: 120, height: 14)
                    Spacer()
                    skeletonLine(width: 70, height: 16)
                }

                // ROW 2: route
                skeletonLine(width: 240, height: 18)

                // ROW 3: time info
                HStack {
                    skeletonLine(width: 90, height: 14)
                    Spacer()
                    skeletonLine(width: 90, height: 14)
                }

                Divider().opacity(0.3)

                // ROW 4: footer
                HStack {
                    skeletonLine(width: 80, height: 12)
                    Spacer()
                    skeletonLine(width: 120, height: 14)
                }
            }
            .padding(16) // ✅ CHUẨN CARD INTERNAL PADDING

            shimmerEffect
                .clipShape(RoundedRectangle(cornerRadius: 24))
        }
        .frame(maxWidth: .infinity)
      //  .padding(.horizontal, 8)
        .frame(height: 160)
    }

    private func skeletonLine(width: CGFloat, height: CGFloat) -> some View {
        RoundedRectangle(cornerRadius: 6)
            .fill(Color.gray.opacity(0.15))
            .frame(width: width, height: height)
    }

    private var shimmerEffect: some View {
        GeometryReader { geo in
            LinearGradient(
                colors: [
                    .clear,
                    .white.opacity(0.6),
                    .clear
                ],
                startPoint: .leading,
                endPoint: .trailing
            )
            .rotationEffect(.degrees(20))
            .offset(x: geo.size.width * shimmerPhase)
        }
        .allowsHitTesting(false)
        .onAppear {
            withAnimation(.linear(duration: 1.4).repeatForever(autoreverses: false)) {
                shimmerPhase = 1.2
            }
        }
    }
}
