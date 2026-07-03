


import SwiftUI

struct FlightDetailItemView: View {
    let flight: FlightItemTabDetail

    private let leftColumnWidth: CGFloat = 70
    private let centerColumnWidth: CGFloat = 8

    var body: some View {
        VStack(spacing: 8) {
            HStack(alignment: .top, spacing: 10) { // từ 12 -> 10
                // LEFT COLUMN (times + duration)
                VStack(alignment: .trailing) {
                    TimeAndDateView(time: flight.departureTime, date: flight.departureDate)

                    Spacer()

                    Text(flight.duration)
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(Color(hex: "0F1330"))
                        .padding(.horizontal, 6)
                        .background(Color.white)

                    Spacer()

                    TimeAndDateView(time: flight.arrivalTime, date: flight.arrivalDate)
                }
                .frame(width: leftColumnWidth)

  
                TimelineColumnView()
                .frame(width: centerColumnWidth)

                // RIGHT COLUMN (cities + card)
                VStack(alignment: .leading) {
                    CityAirportView(
                        city: flight.departureCity,
                        code: flight.departureCode,
                        airport: flight.departureAirport
                    )

                    Spacer()

                    FlightCardDetailView(flight: flight)

                    Spacer()

                    CityAirportView(
                        city: flight.arrivalCity,
                        code: flight.arrivalCode,
                        airport: flight.arrivalAirport
                    )
                }
                .frame(maxWidth: .infinity, alignment: .leading) // 👈 chiếm hết phần còn lại
                .layoutPriority(1)
            }
            .padding(.vertical, 12)
            .padding(.horizontal, 6) //8
            .background(Color.white)
            .cornerRadius(12)

            
            // Layover pill dưới cùng nếu có
            if let layover = flight.layoverInfo, !layover.isEmpty {
                HStack(spacing: 0) {
                    // pill
                    Text(layover)
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(.white)
                        .padding(.vertical, 6)      // nền ôm sát trên/dưới
                        .padding(.horizontal, 14)   // nền ôm sát hai bên
                        .background(
                            Capsule().fill(Color(hex: "#56699D"))
                        )
                        .overlay(
                            Capsule()
                                .stroke(.white.opacity(0.2), lineWidth: 0.5)
                        )
                        .lineLimit(1)
                        .truncationMode(.tail)
                        .minimumScaleFactor(0.85)   // nếu chữ dài vẫn cố gắng thu nhỏ nhẹ

                    Spacer()
                }
               
                .padding(.leading, 25)
                .padding(.trailing, 6)   
                .padding(.top, 2)
                .padding(.bottom, 4)
            }

        
            
        }
    }
}

