



import SwiftUI

struct CancelFlightCardView: View {
    @ObservedObject var vm: CancelBookingViewModel
    @Binding var flight: CancelBookingFlightItem
    
    private var allPassengersSelected: Bool {
        !flight.passengers.isEmpty &&
        flight.passengers.allSatisfy { $0.isSelected }
    }
    private var itineraryChipText: String {
        switch flight.itineraryType {
        case .outbound:
            return "Depart"
        case .inbound:
            return "Return"
        default:
            return ""
        }
    }


    var body: some View {
        VStack(spacing: 12) {

            // ====== PHẦN TICKET CÓ LÕM ======
            ZStack {
                TicketBackground3D_1(
                    dividerRatio: 0.72,                 // có thể tinh chỉnh 0.7–0.75 cho đẹp
                    dividerColor: Color(hex: "#E5E7EB")
                )

                VStack(alignment: .leading, spacing: 10) {

                    // TOP ROW
                    HStack(spacing: 8) {
                        KCheckbox(isOn: flight.isSelected) {
                            vm.toggleFlight(flight.id, isOn: !flight.isSelected)
                        }

                        AirlineLogoBox(
                            urlString: flight.airlineLogoURL,
                            fallbackAsset: "vietnam_airlines_logo",
                            rowHeight: 20,
                            boxWidth: 32
                        )

                        Text(flight.airlineName)
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundColor(Color(hex: "#345091"))

                        Spacer()

                        Text(itineraryChipText)
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundColor(.white)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 4)
                            .background(Color(hex: "#3A6BB2"))
                            .clipShape(Capsule())
                    }

                    // FLIGHT PATH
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

                    // CANCELLATION FEE (nằm ngay trên dashed line)
                    HStack {
                        Text("Cancellation fee")
                            .font(.system(size: 12))
                            .foregroundColor(Color(hex: "#64748B"))
                        Spacer()
                        Text(vm.totalCancellationFeeForFlight(flight))
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundColor(Color(hex: "#EF4444"))
                    }
                    .padding(.top, 8)
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 14)
            }
            .frame(maxWidth: .infinity)

            // ====== PHẦN PASSENGER – CARD RIÊNG, KHÔNG DÍNH LÕM ======
            if flight.isSelected {
                VStack(alignment: .leading, spacing: 12) {

                    HStack {
                        Text("Select passenger(s)")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundColor(Color(hex: "#0F172A"))

                        Spacer()

                        KCheckbox(isOn: allPassengersSelected) {
                            vm.toggleAllPassengers(
                                flightId: flight.id,
                                isOn: !allPassengersSelected
                            )
                        }
                    }

                    VStack(spacing: 8) {
                        ForEach(flight.passengers) { passenger in
                            CancelPassengerRowView(
                                passenger: passenger,
                                isOn: passenger.isSelected,
                                onToggle: { isOn in
                                    vm.togglePassenger(
                                        flightId: flight.id,
                                        passengerId: passenger.id,
                                        isOn: isOn
                                    )
                                }
                            )
                        }
                    }
                }
                .padding(16)
                .background(Color.white)
                .overlay(
                    RoundedRectangle(cornerRadius: 18)
                        .stroke(Color(hex: "#E5E7EB"), lineWidth: 1)
                )
                .cornerRadius(18)
            }
        }
        .padding(.horizontal, 16)
    }
}
