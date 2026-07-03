

import SwiftUI

// MARK: - Public View

struct FlightPathView: View {
    // Animation progress 0 → 1
    @State private var t: CGFloat = 0
    // Force rebuild when leaving screen (prevents keeping old animation state)
    @State private var runToken: Int = 0

    // Tuning
    private let arcFactor: CGFloat = 0.75       // How “arched” the path is (0.0 ~ 1.0+)
    private let duration: Double = 2.8          // Flight duration (seconds)
    private let planeSize: CGFloat = 18         // Plane icon size
    private let trailGapFactor: CGFloat = 0.04  // Small gap between plane tail and trail end
    private let noseAdvanceFactor: CGFloat = 0.35 // Shift plane nose forward to sit tail on trail

    // Option: pass your asset name here if you want (default uses SF Symbol)
    var planeAssetName: String? = "flight"      // Set to nil to use SF Symbol "airplane"

    var body: some View {
        HStack(spacing: 6) {
            // Start point (static)
            endpointDotStatic

            // Curved dashed path + plane
            GeometryReader { geo in
                let rect = CGRect(origin: .zero, size: geo.size)
                let bez  = QuadBezier(
                    p0: CGPoint(x: rect.minX, y: rect.midY),
                    c : CGPoint(x: rect.midX, y: rect.midY - arcFactor * rect.height),
                    p1: CGPoint(x: rect.maxX, y: rect.midY)
                )

                ZStack {
                    // Trail (dashed), only up to near the plane's tail
                    CurvedDashedLine(arcFactor: arcFactor)
                        .trim(from: 0, to: max(0, t - trailGapFactor))
                        .stroke(
                            Color(hex: "#A1A1AA"),
                            style: StrokeStyle(lineWidth: 1, dash: [3, 3])
                        )

                    // Plane drawing
                    let base = bez.point(at: t)
                    let tan  = bez.tangent(at: t)
                    let len  = max(0.0001, hypot(tan.dx, tan.dy))
                    let ux   = tan.dx / len
                    let uy   = tan.dy / len
                    let noseAdvance = planeSize * noseAdvanceFactor
                    let pos = CGPoint(x: base.x + ux * noseAdvance, y: base.y + uy * noseAdvance)

                    planeImage
                        .resizable()
                        .scaledToFit()
                        .frame(width: planeSize, height: planeSize)
                        .rotationEffect(.radians(Double(atan2(tan.dy, tan.dx))))
                        .position(pos)
                        .shadow(color: .black.opacity(0.1), radius: 1, x: 0, y: 1)
                        .opacity(t > 0 ? 1 : 0) // avoid a flash at 0
                        .allowsHitTesting(false)
                }
            }
            .frame(maxWidth: .infinity, minHeight: 24, maxHeight: 24)

            // Destination point (subtle pulse)
            endpointDotPulse
        }
        .frame(height: 24)
        .id(runToken) // force rebuild when needed
        .onAppear {
            // Reset instantly (no animation) so it always starts from origin
            withTransaction(Transaction(animation: nil)) { t = 0 }
            // Kick animation on next runloop (ensures layout ready)
            DispatchQueue.main.async {
                withAnimation(.linear(duration: duration).repeatForever(autoreverses: false)) {
                    t = 1
                }
            }
        }
        .onDisappear {
            // Stop & reset — next appear will start fresh
            withTransaction(Transaction(animation: nil)) { t = 0 }
            // Force a new identity so SwiftUI won't reuse the old view state
            runToken += 1
        }
    }

    // MARK: - Subviews

    private var endpointDotStatic: some View {
        ZStack {
            Circle()
                .stroke(Color(hex: "#A1A1AA"), lineWidth: 1)
                .frame(width: 10, height: 10)
            Circle()
                .fill(Color.black)
                .frame(width: 4, height: 4)
        }
    }

    private var endpointDotPulse: some View {
        PulsingEndpointDot(
            baseStroke: Color(hex: "#A1A1AA"),
            coreFill: .black
        )
    }

    private var planeImage: Image {
        if let name = planeAssetName, !name.isEmpty, UIImage(named: name) != nil {
            return Image(name)
        } else {
            // Fallback (no asset) — works out of the box
            return Image(systemName: "airplane")
        }
    }
}

// MARK: - Dashed curved path

struct CurvedDashedLine: Shape {
    let arcFactor: CGFloat
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let p0 = CGPoint(x: rect.minX, y: rect.midY)
        let p1 = CGPoint(x: rect.maxX, y: rect.midY)
        let c  = CGPoint(x: rect.midX, y: rect.midY - arcFactor * rect.height)
        path.move(to: p0)
        path.addQuadCurve(to: p1, control: c)
        return path
    }
}

// MARK: - Quadratic Bezier helpers

private struct QuadBezier {
    let p0: CGPoint
    let c : CGPoint
    let p1: CGPoint

    func point(at t: CGFloat) -> CGPoint {
        let u  = 1 - t
        let tt = t * t
        let uu = u * u
        return CGPoint(
            x: uu * p0.x + 2 * u * t * c.x + tt * p1.x,
            y: uu * p0.y + 2 * u * t * c.y + tt * p1.y
        )
    }

    func tangent(at t: CGFloat) -> CGVector {
        let u = 1 - t
        return CGVector(
            dx: 2 * u * (c.x - p0.x) + 2 * t * (p1.x - c.x),
            dy: 2 * u * (c.y - p0.y) + 2 * t * (p1.y - c.y)
        )
    }
}

// MARK: - Pulsing destination dot (lightweight)

private struct PulsingEndpointDot: View {
    let baseStroke: Color
    let coreFill: Color
    @State private var pulse = false

    var body: some View {
        ZStack {
            Circle()
                .stroke(baseStroke.opacity(0.6), lineWidth: 1)
                .frame(width: 16, height: 16)
                .scaleEffect(pulse ? 1.5 : 1.0)
                .opacity(pulse ? 0.0 : 0.6)

            Circle()
                .stroke(baseStroke.opacity(0.5), lineWidth: 1)
                .frame(width: 12, height: 12)
                .scaleEffect(pulse ? 1.3 : 1.0)
                .opacity(pulse ? 0.0 : 0.5)

            Circle()
                .stroke(baseStroke, lineWidth: 1)
                .frame(width: 10, height: 10)

            Circle()
                .fill(coreFill)
                .frame(width: 4, height: 4)
        }
        .onAppear {
            withAnimation(.easeOut(duration: 1.8).repeatForever(autoreverses: false)) {
                pulse = true
            }
        }
    }
}

// MARK: - Color helper

extension Color {
    init(hex: String, alpha: Double = 1.0) {
        var hexSanitized = hex.trimmingCharacters(in: .whitespacesAndNewlines)
        hexSanitized = hexSanitized.replacingOccurrences(of: "#", with: "")

        var rgb: UInt64 = 0
        Scanner(string: hexSanitized).scanHexInt64(&rgb)

        let r, g, b: Double
        switch hexSanitized.count {
        case 6:
            r = Double((rgb & 0xFF0000) >> 16) / 255.0
            g = Double((rgb & 0x00FF00) >> 8) / 255.0
            b = Double(rgb & 0x0000FF) / 255.0
        default:
            r = 1; g = 1; b = 1
        }

        self.init(.sRGB, red: r, green: g, blue: b, opacity: alpha)
    }
}

// MARK: - Preview

struct FlightPathView_Previews: PreviewProvider {
    static var previews: some View {
        VStack(spacing: 16) {
            Text("FlightPathView (asset 'flight' if available, else SF Symbol)")
                .font(.headline)
            HStack {
                Text("From")
                FlightPathView(planeAssetName: "flight") // thử asset
                Text("To")
            }
            .padding()

            HStack {
                Text("From")
                FlightPathView(planeAssetName: nil) // fallback SF Symbol
                Text("To")
            }
            .padding()
        }
        .padding()
        .previewLayout(.sizeThatFits)
    }
}
