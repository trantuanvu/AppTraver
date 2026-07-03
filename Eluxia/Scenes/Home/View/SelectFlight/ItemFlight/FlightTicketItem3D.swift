

import SwiftUI


struct FlightTicketItem3D: View {
    let item: FlightItem
    var onViewDetails: (() -> Void)? = nil
    var onTap: (() -> Void)?

    var body: some View {
        HStack {
            Spacer(minLength: 0)

            ZStack {
                // 🎯 1 ticket – 1 đường xé
                //0.68
                TicketBackground3D_1(dividerRatio: 0.74)

                VStack(spacing: 8) {
                    AirlineInfoView(
                        iconLink: item.airlineLogo,
                        name: item.airlineName,
                        agency: item.airlineAgency,
                        cabin: item.cabinName
                    )
                    .frame(maxWidth: .infinity, alignment: .leading)

                    HStack(alignment: .top, spacing: 4) {
                        FlightPointView(
                            date: item.departureDate,
                            time: item.departureTime,
                            city: item.departureCity,
                            code: item.departureCode
                        )

                        FlightPathView_(
                            stops: item.stopsText.description,
                            stopDuration: item.stopDuration
                        )

                        FlightPointView(
                            date: item.arrivalDate,
                            time: item.arrivalTime,
                            city: item.arrivalCity,
                            code: item.arrivalCode
                        )
                    }
                    .padding(.bottom, 4)

                    HStack {
                        Button(action: { onViewDetails?() }) {
                            HStack(spacing: 4) {
                                Text("View details")
                                    .font(.system(size: 14))
                                    .foregroundColor(Color(hex: "#71717A"))
                                Image("nav_detail")
                                    .resizable()
                                    .frame(width: 20, height: 20)
                            }
                        }
                        .buttonStyle(.plain)

                        Spacer()
                        PriceInfoView(avgPrice: item.avgPriceText)
                    }
                    .padding(.top, 20)
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
            }
            .frame(height: 180)
            .contentShape(Rectangle())
            .onTapGesture { onTap?() }

            Spacer(minLength: 0)
        }
    }
}



struct TicketBackground3D: View {
    let dividerRatio: CGFloat
    var dividerColor: Color = .gray.opacity(0.5)

    private let cornerRadius: CGFloat = 16
    private let notchRadius: CGFloat = 12

    var body: some View {
        GeometryReader { geo in
            let dividerY = geo.size.height * dividerRatio

            ZStack {
                // 1️⃣ Nền ticket
                RoundedRectangle(cornerRadius: cornerRadius)
                    .fill(
                        LinearGradient(
                            colors: [Color.white, Color(hex: "#F7F8FC")],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .shadow(color: .black.opacity(0.06), radius: 10, y: 4)

                // 2️⃣ Notch trái
                Circle()
                    .fill(Color(hex: "#F7F8FC"))
                    .frame(width: notchRadius * 2, height: notchRadius * 2)
                    .position(x: 0, y: dividerY)

                // 3️⃣ Notch phải
                Circle()
                    .fill(Color(hex: "#F7F8FC"))
                    .frame(width: notchRadius * 2, height: notchRadius * 2)
                    .position(x: geo.size.width, y: dividerY)

                // 4️⃣ Dashed divider
                DashedDivider()
                    .stroke(style: StrokeStyle(lineWidth: 1, dash: [6]))
                    .foregroundColor(dividerColor)
                    .frame(height: 1)
                    .position(x: geo.size.width / 2, y: dividerY)
            }
        }
    }
}


// Shape ticket cao cấp: notch lõm mềm
struct TicketShape3D: Shape {
    let dividerRatio: CGFloat
    
    func path(in rect: CGRect) -> Path {
        let cornerRadius: CGFloat = 12
        let notchRadius: CGFloat = 12
        let dividerY = rect.height * dividerRatio
        
        var path = Path()
        
        // Top-left
        path.move(to: CGPoint(x: rect.minX + cornerRadius, y: rect.minY))
        path.addQuadCurve(to: CGPoint(x: rect.minX, y: rect.minY + cornerRadius),
                          control: CGPoint(x: rect.minX, y: rect.minY))
        
        // Left edge to notch
        path.addLine(to: CGPoint(x: rect.minX, y: dividerY - notchRadius))
        path.addArc(center: CGPoint(x: rect.minX, y: dividerY),
                    radius: notchRadius,
                    startAngle: .degrees(-90),
                    endAngle: .degrees(90),
                    clockwise: false)
        path.addLine(to: CGPoint(x: rect.minX, y: rect.maxY - cornerRadius))
        
        // Bottom-left corner
        path.addQuadCurve(to: CGPoint(x: rect.minX + cornerRadius, y: rect.maxY),
                          control: CGPoint(x: rect.minX, y: rect.maxY))
        
        // Bottom edge
        path.addLine(to: CGPoint(x: rect.maxX - cornerRadius, y: rect.maxY))
        path.addQuadCurve(to: CGPoint(x: rect.maxX, y: rect.maxY - cornerRadius),
                          control: CGPoint(x: rect.maxX, y: rect.maxY))
        
        // Right edge to notch
        path.addLine(to: CGPoint(x: rect.maxX, y: dividerY + notchRadius))
        path.addArc(center: CGPoint(x: rect.maxX, y: dividerY),
                    radius: notchRadius,
                    startAngle: .degrees(90),
                    endAngle: .degrees(-90),
                    clockwise: false)
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.minY + cornerRadius))
        
        // Top-right corner
        path.addQuadCurve(to: CGPoint(x: rect.maxX - cornerRadius, y: rect.minY),
                          control: CGPoint(x: rect.maxX, y: rect.minY))
        
        path.closeSubpath()
        
        return path
    }
}

struct DashedDivider: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.minX + 12, y: rect.midY))
        path.addLine(to: CGPoint(x: rect.maxX - 12, y: rect.midY))
        return path
    }
}
