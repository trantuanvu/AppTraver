


import SwiftUI
import SDWebImageSwiftUI
#if canImport(SDWebImageSVGCoder)
import SDWebImage
import SDWebImageSVGCoder
#endif

// MARK: - Logo Box

struct AirlineLogoBox: View {
    let urlString: String?
    let fallbackAsset: String
    let rowHeight: CGFloat
    let boxWidth: CGFloat

    private let internalWidthBoost: CGFloat = 1.08
    private static var didRegisterSVGCoder = false

    init(urlString: String?, fallbackAsset: String, rowHeight: CGFloat, boxWidth: CGFloat) {
        self.urlString = urlString
        self.fallbackAsset = fallbackAsset
        self.rowHeight = rowHeight
        self.boxWidth = boxWidth
        Self.registerSVGCoderIfNeeded()
    }

    /// Các URL multi–airline đặc biệt => dùng asset local
    private var isMultiAirlineIcon: Bool {
        guard let raw = urlString?.lowercased() else { return false }
        return raw.contains("airlines.svg") || raw.contains("multiple-flights.svg")
    }

    var body: some View {
        let padH: CGFloat = 4
        let innerMaxW = min((boxWidth - padH * 2) * internalWidthBoost,
                            boxWidth - padH * 2)
        let innerMaxH = rowHeight

        ZStack {
            if isMultiAirlineIcon {
                // 1) Multi–airline -> luôn dùng ảnh local
                Image("airlines_logo")
                    .resizable()
                    .scaledToFit()
                    .frame(width: innerMaxW, height: innerMaxH)
                    .clipped()
                    .transition(.identity)
                    .onAppear {
                        print("🖼 dùng local airlines_logo cho multi-airline")
                    }

            } else if
                let s = urlString?.trimmingCharacters(in: .whitespacesAndNewlines),
                !s.isEmpty,
                let url = URL(string: s)
            {
                // 2) Logo thường -> SDWebImage (URL đã được sanitize từ FlightUIMapper)
                WebImage(url: url)
                    .resizable()
                    .scaledToFit()
                    .frame(width: innerMaxW, height: innerMaxH)
                    .clipped()
                    .transition(.identity)
                    .onAppear {
                        print("🖼 load logo:", url.absoluteString)
                    }
                    

            } else {
                // 3) Không có URL -> fallback local
                Image(fallbackAsset)
                    .resizable()
                    .scaledToFit()
                    .frame(width: innerMaxW, height: innerMaxH)
                    .clipped()
                    .transition(.identity)
                    .onAppear {
                        print("🖼 dùng fallback:", fallbackAsset)
                    }
            }
        }
        .padding(.horizontal, padH)
        .frame(width: boxWidth, height: rowHeight, alignment: .center)
        .fixedSize(horizontal: false, vertical: true)
        .accessibilityHidden(true)
        .animation(nil, value: urlString)
    }

    private static func registerSVGCoderIfNeeded() {
        #if canImport(SDWebImageSVGCoder)
        guard !didRegisterSVGCoder else { return }
        if !(SDImageCodersManager.shared.coders?.contains(where: { $0 is SDImageSVGCoder }) ?? false) {
            SDImageCodersManager.shared.addCoder(SDImageSVGCoder.shared)
            didRegisterSVGCoder = true
            print("✅ Registered SDImageSVGCoder")
        }
        #endif
    }
}

// MARK: - Airline Info

struct AirlineInfoView: View {
    let iconLink: String
    let name: String
    let agency: String
    let cabin: String

    private let fallbackAsset = "air_asia_logo"

    var body: some View {
        let rowHeight: CGFloat  = 30
        let boxWidth: CGFloat   = 48
        let gap: CGFloat        = 8
        let cabinWidth: CGFloat = 60

        HStack(spacing: 4) {
            AirlineLogoBox(
                urlString: iconLink.isEmpty ? nil : iconLink,
                fallbackAsset: fallbackAsset,
                rowHeight: rowHeight,
                boxWidth: boxWidth
            )

            Text(name)
                .font(.system(size: 12, weight: .semibold))
                .foregroundColor(Color(hex: "#345091"))
                .lineLimit(1)
                .truncationMode(.tail)
                .minimumScaleFactor(0.85)
                .allowsTightening(true)
                .layoutPriority(0)

            Spacer(minLength: gap)

            Text(cabin)
                .font(.system(size: 10, weight: .medium))
                .foregroundColor(Color(hex: "#71717A"))
                .lineLimit(1)
                .truncationMode(.tail)
                .frame(width: cabinWidth, alignment: .trailing)
                .layoutPriority(1)
        }
        .frame(height: rowHeight)
    }
}



