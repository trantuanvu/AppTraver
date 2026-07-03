

import SwiftUI

struct MyBookingsListSection: View {
    @EnvironmentObject var vm: MyBookingsViewModel
    @EnvironmentObject var passengerVM: PassengerInfoViewModel
    @EnvironmentObject var bookingRouter: BookingRouter
    @EnvironmentObject var flightVM: YourFlightViewModel
    @EnvironmentObject var homeVM: HomeViewModel

    // callback mở cancel sheet ở ngoài
    let onCancelBooking: (String) -> Void

    var body: some View {
        content
    }

    @ViewBuilder
    private var content: some View {
        if vm.isLoading && vm.bookings.isEmpty {
            ProgressView()
                .frame(maxWidth: .infinity,
                       minHeight: 120,
                       alignment: .center)

        } else if vm.showEmptyState {
            MyBookingsEmptyView()
                .frame(maxWidth: .infinity,
                       minHeight: 200)

        } else {

            LazyVStack(spacing: 16) {
                ForEach(vm.bookings) { booking in
                    MyBookingCardView(
                        booking: booking,
                        onViewDetails: { bookingId in
                            Task { await confirmBookingAndNavigate(bookingId: bookingId) }
                        },
                        onContinuePayment: { _ in
                            Task { await resumePayment(bookingId: booking.id) }
                        },
                        onCancelBooking: { bookingId in
                            onCancelBooking(bookingId)
                        }
                    )
                    .onAppear {
                        Task {
                            await vm.loadMoreIfNeeded(currentItem: booking)
                        }
                    }
                }

                // 🔥 Spinner auto load (không còn button)
                if vm.isLoadingMore {
                    ProgressView()
                        .padding()
                }
            }
        
        }
    }

    // giữ nguyên logic cũ

    private func confirmBookingAndNavigate(bookingId: String) async {
        passengerVM.bookingId = bookingId
     
        print("confirmBookingState = \(passengerVM.confirmBookingState)")
       await passengerVM.fetchBookingSummaryAndApplyPrice()
        await passengerVM.confirmBooking()

        if case .success(_) = passengerVM.confirmBookingState {
            passengerVM.bookingconfirmTitle = "Booking details"
            
            // 🔥 FIX HERE: tránh duplicate
            if !bookingRouter.path.contains(where: {
                if case .bookingConfirmation(_) = $0 { return true } else { return false }
            }) {
                bookingRouter.path.append(.bookingConfirmation("Booking details"))
            } else {
                // Nếu đã có rồi, pop tới nó (hoặc reset)
                bookingRouter.popToBookingConfirmation()
            }
        } else {
            print("Booking confirmation failed.")
        }
    }


    @MainActor
    private func resumePayment(bookingId: String) async {

        // 1️⃣ Đánh dấu đang resume
        passengerVM.isResumingPayment = true

        // 2️⃣ Reset UI nhạy cảm (KHÔNG reset data)
        passengerVM.resetPaymentUIOnly()

        // 3️⃣ Set context
        passengerVM.bookingId = bookingId
        passengerVM.paymentEntrySource = .resumeFromMyBooking

        // 4️⃣ Fetch + hydrate data
        passengerVM.isPaymentLoading = true
        await passengerVM.fetchBookingSummaryAndApplyPrice()
        passengerVM.isPaymentLoading = false

        // 🔥 CHỈ MAP CARD
          passengerVM.hydrateSelectedTicketsForResume()
        
        // 4️⃣a️⃣ Map flightSummary -> tickets đúng viewModel

        guard let bookingData = passengerVM.confirmedBookingInfo else {
            print("❌ Resume payment failed: no booking summary")
            passengerVM.isResumingPayment = false
            return
        }
     
        // Map key search
        hydrateHomeSearchContext(from: bookingData)
        //
        // 1️⃣ Map flightSummary -> SelectedCard
        passengerVM.mapSelectedTickets(from: bookingData)

        // 5️⃣ Reset navigation stack SAU KHI data OK
        bookingRouter.path.removeAll()
        bookingRouter.path.append(.payment)

        // 6️⃣ Release resume flag (delay nhẹ cho UI ổn định)
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            self.passengerVM.isResumingPayment = false
        }
    }
    
    @MainActor
    private func hydrateHomeSearchContext(
        from booking: ConfirmBookingData
    ) {

        guard let flight = booking.flightSummary?.first else {
            return
        }

        guard
            let origin = flight.originAirport,
            let destination = flight.destinationAirport
        else {
            print("❌ Missing airport info")
            return
        }

        homeVM.flights = [
            FlightSegment(
                fromCode: origin.airportCode ?? "",
                fromCity: origin.cityName ?? "",
                toCode: destination.airportCode ?? "",
                toCity: destination.cityName ?? "",
                departDate: Date()
            )
        ]

        if let departureTime = flight.departureTime,
           let departDate = ISO8601DateFormatter().date(from: departureTime) {
            homeVM.departDate = departDate
        }

        let pax = booking.passengers ?? []

        homeVM.adults = pax.filter {
            ($0.type ?? "").uppercased() == "ADT"
        }.count

        homeVM.children = pax.filter {
            ($0.type ?? "").uppercased() == "CHD"
        }.count

        homeVM.infants = pax.filter {
            ($0.type ?? "").uppercased() == "INF"
        }.count
    }

}

