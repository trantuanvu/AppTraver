



import SwiftUI

enum FlightCardContext {
    case yourFlight
    case passengerInfo

    var dividerColor: Color {
        switch self {
        case .yourFlight:     return Color(hex: "#3F95DB")
        case .passengerInfo:  return Color(hex: "#3F95DB")
        }
    }
    var tagColor: Color {
        switch self {
        case .yourFlight:     return Color(hex: "#345091")
        case .passengerInfo:  return Color(hex: "#345091")
        }
    }
}

struct TicketCardView: View {
    let data: TicketCardData
    var context: FlightCardContext = .yourFlight
    var preferredWidth: CGFloat? = nil
    var onViewDetails: (() -> Void)? = nil
    var onTap: (() -> Void)? = nil
    private let cardHeight: CGFloat = 176

    var body: some View {
        ZStack {
            TicketBackground3D(
                dividerRatio: 0.70,
                dividerColor: context.dividerColor
            )

            VStack(spacing: 8) {
                AirlineYourFlightView(
                    logo: data.airlineLogo,
                    name: data.airlineName,
                    agency: data.airlineAgency,
                    cabin: data.cabinName,
                    context: context
                )
                .frame(maxWidth: .infinity, alignment: .leading)

                HStack(alignment: .top, spacing: 4) {
                    FlightPointView(
                        date: data.departureDateText,
                        time: data.departureTimeText,
                        city: data.departureCity,
                        code: data.departureCode
                    )

                    FlightPathView_(
                        stops: data.stops.description,
                        stopDuration: data.durationText
                    )

                    FlightPointView(
                        date: data.arrivalDateText,
                        time: data.arrivalTimeText,
                        city: data.arrivalCity,
                        code: data.arrivalCode
                    )
                }
                .padding(.bottom, 4)

                HStack {
                    Button(action: { onViewDetails?() }) {
                        HStack(spacing: 4) {
                            Text("View details")
                                .font(.system(size: 14))
                                .foregroundColor(Color(hex: "#71717A"))

                            Spacer()

                            Image("nav_detail")
                                .resizable()
                                .frame(width: 30, height: 30)
                        }
                    }
                    // Nếu muốn show avgPrice bên phải, mở comment:
                    // if let p = data.avgPriceText {
                    //     Spacer()
                    //     PriceInfoView(avgPrice: p)
                    // }
                }
                .padding(.top, 10)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
        }
       // .frame(width: 382, height: 176)
        .frame(width: preferredWidth, height: cardHeight)
        .contentShape(Rectangle())
        .onTapGesture { onTap?() }
    }
}



