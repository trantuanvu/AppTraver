





import SwiftUI
import SDWebImageSwiftUI
#if canImport(SDWebImageSVGCoder)
import SDWebImage
import SDWebImageSVGCoder
#endif

struct FlightCardDetailView: View {
    let flight: FlightItemTabDetail
    private let fallbackAsset = "super_Air_Jet_logo"
    // 1) Thêm ở đầu view:
    @State private var rowWidth: CGFloat = 0

    private struct RowWidthKey: PreferenceKey {
        static var defaultValue: CGFloat = 0
        static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) {
            value = nextValue()
        }
    }


    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .top, spacing: 12) {

                // === LOGO (giữ UI cũ, chỉ sửa load URL) ===
                Group {
                    if let url = sanitizeURL(flight.airlineLogo) {
                        WebImage(url: url,
                                 options: [.retryFailed, .highPriority, .scaleDownLargeImages])
                            .resizable()
                            .scaledToFit()
                          
                    } else {
                        Image(fallbackAsset)
                            .resizable()
                            .scaledToFit()
                    }
                }
                .frame(width: 40, height: 40)

                VStack(alignment: .leading, spacing: 4) {
                    Text(flight.airlineName)
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(Color(hex: "0F1330"))

                    Text("\(flight.cabinClass) • \(flight.flightNumber) • \(flight.equipment)")
                        .font(.system(size: 12))
                        .foregroundColor(Color(hex: "0F1330"))
                        .lineLimit(1)
                        .minimumScaleFactor(0.9)
                        .allowsTightening(true)
                        .truncationMode(.tail)
                        .layoutPriority(2)
                }
                Spacer()
            }
            // ===> BẰNG KHỐI NÀY:
            Group {
                let oneLine = rowWidth >= 330

                if oneLine {
                    HStack(spacing: 12) {
                        HStack(spacing: 6) {
                            Image("backpack").resizable().scaledToFit().frame(width: 16, height: 16)
                            Text("Cabin baggage: \(flight.cabinBaggage)")
                                .font(.system(size: 12, weight: .medium))
                                .foregroundColor(Color(hex: "0F1330"))
                                .lineLimit(1)
                                .minimumScaleFactor(0.9)
                                .layoutPriority(1)
                        }

                        Circle().fill(Color(hex: "#56699D")).frame(width: 4, height: 4)

                        HStack(spacing: 6) {
                            Image("luggage").resizable().scaledToFit().frame(width: 16, height: 16)
                            Text("Checked baggage: \(flight.checkedBaggage)")
                                .font(.system(size: 12, weight: .medium))
                                .foregroundColor(Color(hex: "0F1330"))
                                .lineLimit(1)
                                .minimumScaleFactor(0.9)
                                .layoutPriority(1)
                        }

                        Spacer(minLength: 0)
                    }
                } else {
                    VStack(alignment: .leading, spacing: 6) {
                        HStack(spacing: 6) {
                            Image("backpack").resizable().scaledToFit().frame(width: 16, height: 16)
                            Text("Cabin baggage: \(flight.cabinBaggage)")
                                .font(.system(size: 12, weight: .medium))
                                .foregroundColor(Color(hex: "0F1330"))
                                .lineLimit(1)
                                .minimumScaleFactor(0.9)
                                .layoutPriority(1)
                        }
                        HStack(spacing: 6) {
                            Image("luggage").resizable().scaledToFit().frame(width: 16, height: 16)
                            Text("Checked baggage: \(flight.checkedBaggage)")
                                .font(.system(size: 12, weight: .medium))
                                .foregroundColor(Color(hex: "0F1330"))
                                .lineLimit(1)
                                .minimumScaleFactor(0.9)
                                .layoutPriority(1)
                        }
                    }
                }
            }
            // đo width KHÔNG chiếm chỗ
            .background(
                GeometryReader { proxy in
                    Color.clear
                        .preference(key: RowWidthKey.self, value: proxy.size.width)
                }
            )
            // nhận width đo được
            .onPreferenceChange(RowWidthKey.self) { rowWidth = $0 }
            // giữ chiều cao gọn như cũ (nếu muốn)
            .padding(.top, -10)
            .frame(minHeight: 18)


        }
        .padding(12)
        .frame(maxWidth: .infinity, minHeight: 112, alignment: .leading)
        .background(Color(hex: "F7F6FA"))
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color(hex: "#56699D"), lineWidth: 1)
        )
        .onAppear {
            // Bật SVG decoder nếu có logo .svg
            #if canImport(SDWebImageSVGCoder)
            SDImageCodersManager.shared.addCoder(SDImageSVGCoder.shared)
            #endif
        }
    }
}

// MARK: - URL sanitizer (chỉ thêm để load URL chắc chắn, không đổi UI)
private func sanitizeURL(_ raw: String?) -> URL? {
    guard var s = raw?.trimmingCharacters(in: .whitespacesAndNewlines),
          !s.isEmpty else { return nil }

    s = s.replacingOccurrences(of: "\\", with: "/")

    if s.hasPrefix("//") { s = "https:" + s }
    if s.hasPrefix("http://") { s = s.replacingOccurrences(of: "http://", with: "https://") }

    if !s.hasPrefix("https://"), !s.hasPrefix("http://"),
       let host = s.split(separator: "/").first, host.contains(".") {
        s = "https://" + s
    }

    if let direct = URL(string: s) { return direct }

    var comps: URLComponents
    if let tmp = URL(string: s),
       let tmpComps = URLComponents(url: tmp, resolvingAgainstBaseURL: false) {
        comps = tmpComps
    } else {
        let parts = s.split(separator: "/", maxSplits: 1, omittingEmptySubsequences: true)
        comps = URLComponents()
        comps.scheme = "https"
        comps.host = String(parts.first ?? "")
        comps.path = parts.count > 1 ? "/" + String(parts[1]) : ""
    }

    if !comps.path.isEmpty {
        comps.percentEncodedPath =
            comps.path.addingPercentEncoding(withAllowedCharacters: .urlPathAllowed) ?? comps.path
    }
    if let q = comps.query, !q.isEmpty {
        comps.percentEncodedQuery =
            q.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed)
    }
    if let f = comps.fragment, !f.isEmpty {
        comps.percentEncodedFragment =
            f.addingPercentEncoding(withAllowedCharacters: .urlFragmentAllowed)
    }
    return comps.url
}
