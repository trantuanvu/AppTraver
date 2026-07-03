

import SwiftUI

struct FlightRowView: View {
    let flight: MyBookingFlightItem

    var body: some View {
        VStack(spacing: 8) {

            HStack {
                AirlineLogoBox(
                    urlString: flight.airlineLogoURL,
                    fallbackAsset: "vietnam_airlines_logo",
                    rowHeight: 24,
                    boxWidth: 40
                )
                
                Text(flight.airlineName)
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(Color(hex: "#345091"))
                    .lineLimit(1)
                
                Spacer()
                
                // ✅ CHỐT LOGIC UI Ở ĐÂY
                if flight.showStatus {
                    
                    Text(flight.flightStatusText)
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(.white)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 4)
                        .background(Color(hex: flight.flightStatusColorHex))
                        .clipShape(Capsule())
                }
            }

            HStack(alignment: .top, spacing: 4) {
                FlightPointView_(
                    date: flight.departureDateText,
                    time: flight.departureTimeText,
                    city: flight.originCity,
                    code: flight.originCode
                )

                FlightPathView_(
                    stops: flight.stopsText,
                    stopDuration: flight.durationText
                )

                FlightPointView_(
                    date: flight.arrivalDateText,
                    time: flight.arrivalTimeText,
                    city: flight.destinationCity,
                    code: flight.destinationCode
                )
            }
        }
    }
}
