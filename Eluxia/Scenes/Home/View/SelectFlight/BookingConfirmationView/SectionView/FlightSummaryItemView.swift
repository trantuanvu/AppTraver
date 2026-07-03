


import SwiftUI
import SDWebImageSwiftUI

struct FlightSummaryItemView: View {
    let summary: FlightSummary
    let index: Int
    var onViewDetails: (() -> Void)? = nil
    var onTap: (() -> Void)? = nil

    private let fallbackAsset = "vietnam_airlines_logo"

    // MARK: - Airline info
    private var airlineIconURL: URL? {
        if let link = summary.airlines?.iconLink, !link.isEmpty {
            return URL(string: link)
        }
        return nil
    }

    private var airlineNameText: String {
        if let first = summary.airlines?.airlineInfos?.first {
            if let name = first.name, !name.isEmpty { return name }
            if let code = first.code, !code.isEmpty { return code }
        }
        return "Airline"
    }

    // MARK: - Airport info
    private var originCode: String { summary.originAirport?.airportCode ?? "--" }
    private var originCity: String { summary.originAirport?.cityName ?? "" }
    private var destinationCode: String { summary.destinationAirport?.airportCode ?? "--" }
    private var destinationCity: String { summary.destinationAirport?.cityName ?? "" }

    // MARK: - Time
    private var departTimeDate: (time: String, date: String) { splitDateTime(from: summary.departureTime) }
    private var arriveTimeDate: (time: String, date: String) { splitDateTime(from: summary.arrivalTime) }

    // MARK: - Booking
    private var bookingCodeText: String { summary.bookingCode ?? "-" }

    // MARK: - Duration & stops
    private var totalDurationText: String {
        let minutes = summary.flightSegments?.compactMap { $0.duration }.reduce(0, +) ?? 0
        return formatDuration(minutes: minutes)
    }

    private var stopsText: String {
        let count = max((summary.flightSegments?.count ?? 1) - 1, 0)
        if count == 0 { return "Direct" }
        if count == 1 { return "1 stop" }
        return "\(count) stops"
    }

    private var flightChipText: String {
        summary.itineraryType == .outbound ? "Depart" : "Return"
    }

    // MARK: - Body
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {

            // ======================
            // BOOKING HEADER (OUTSIDE)
            // ======================
            Text("Booking code (PNR): \(bookingCodeText)")
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(Color(hex: "#4FAFE8"))
                .padding(.bottom, 8)
               // .padding(.leading, 16)

            // ======================
            // TICKET
            // ======================
            VStack(spacing: 0) {

                // ===== BODY =====
                VStack(spacing: 12) {

                    // Airline row
                    HStack(spacing: 8) {
                        if let url = airlineIconURL {
                            WebImage(url: url)
                                .resizable()
                                .scaledToFit()
                                .frame(width: 40, height: 24)
                        } else {
                            Image(fallbackAsset)
                                .resizable()
                                .scaledToFit()
                                .frame(width: 40, height: 24)
                        }

                        Text(airlineNameText)
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundColor(Color(hex: "#4FAFE8"))
                            .lineLimit(1)

                        Spacer()

                        Text(flightChipText)
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundColor(Color(hex: "#3F95DB"))
                            .padding(.horizontal, 10)
                            .padding(.vertical, 4)
                            //.background(Color(hex: "#ECF9FF"))
                            .background(
                                Capsule()
                                    .fill(Color(hex: "#ECF9FF"))
                                    .shadow(color: Color.black.opacity(0.08), radius: 4, x: 0, y: 2)
                            )
                            .clipShape(Capsule())
                    }

                    // Flight points
                    HStack(alignment: .top, spacing: 12) {
                        FlightPointView_(
                            date: departTimeDate.date,
                            time: departTimeDate.time,
                            city: originCity,
                            code: originCode,
                            context: .yourFlight
                        )

                        FlightPathView_(
                            stops: stopsText,
                            stopDuration: totalDurationText
                        )
                        .frame(maxWidth: .infinity)
                        .padding(.top, 6)

                        FlightPointView_(
                            date: arriveTimeDate.date,
                            time: arriveTimeDate.time,
                            city: destinationCity,
                            code: destinationCode,
                            context: .yourFlight
                        )
                    }
                }
                .padding(.horizontal, 16)
                .padding(.top, 16)
                .padding(.bottom, 14)

                // ===== FOOTER (CÁCH NOTCH) =====
                HStack {
                    Spacer()
                    Button(action: { onViewDetails?() }) {
                        HStack(spacing: 6) {
                            Text("View details")
                                .font(.system(size: 14))
                                .foregroundColor(Color(hex: "#71717A"))
                            Spacer()
                            Image("nav_detail")
                                .resizable()
                                .frame(width: 18, height: 18)
                        }
                    }
                    .buttonStyle(.plain)
                }
                .padding(.horizontal, 16)
                .padding(.top, 18)   // 🔥 khoảng cách an toàn với vé xé rách
                .padding(.bottom, 14)
            }
            .background(
                TicketBackground3D_1(
                    dividerRatio: 0.72,
                    dividerColor: Color(hex: "#D1D5DB")
                )
            )
            .clipShape(RoundedRectangle(cornerRadius: 20))
            .shadow(color: .black.opacity(0.12), radius: 10, y: 4)
            .contentShape(Rectangle())
           // .onTapGesture { onTap?() }
            .onTapGesture {
                onViewDetails?()
            }
        }
    }
}

// MARK: - Helpers

private func splitDateTime(from value: String?) -> (String, String) {
    guard let raw = value else { return ("--", "") }
    let parts = raw.replacingOccurrences(of: "T", with: " ").split(separator: " ")
    let date = parts.first.map(String.init) ?? ""
    let time = parts.count > 1 ? String(parts[1].prefix(5)) : ""
    return (time, date)
}

private func formatDuration(minutes: Int) -> String {
    guard minutes > 0 else { return "--" }
    let h = minutes / 60
    let m = minutes % 60
    if h > 0 && m > 0 { return "\(h)h \(m)m" }
    if h > 0 { return "\(h)h" }
    return "\(m)m"
}
