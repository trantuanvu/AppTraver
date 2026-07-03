



import Foundation

enum MyBookingUIMapper {

    static func map(_ dto: MyBookingDTO) -> MyBookingCardItem {
        
        let isRoundTrip = dto.airTripType == "Return"
        // =====================================================
        // 1️⃣ MAP ALL FLIGHTS
        // =====================================================
        let flights: [MyBookingFlightItem] = dto.itineraries.enumerated().map { index, it in

            let dep = splitDateTime(it.departureTime)
            let arr = splitDateTime(it.arrivalTime)
            let duration = formatDuration(it.duration)
            let stopsText = it.stops == 0 ? "Direct" : "\(it.stops) stop"

           // let flightStatusEnum = BookingStatus(rawValue: it.status) ?? .unknown
            let flightStatusEnum = BookingStatus(rawValue: dto.status?.rawValue ?? "" ) ?? .unknown
            // 🔥 CHỈ SHOW STATUS Ở CARD ĐẦU
            let shouldShowStatus =
                   !isRoundTrip || index == 0

            return MyBookingFlightItem(
                id: it.id,
                airlineName: it.airlines.airlineInfos.first?.name ?? "",
                airlineLogoURL: it.airlines.iconLink,
                originCode: it.originAirport.airportCode,
                originCity: it.originAirport.cityName,
                destinationCode: it.destinationAirport.airportCode,
                destinationCity: it.destinationAirport.cityName,
                departureDateText: dep.date,
                departureTimeText: dep.time,
                arrivalDateText: arr.date,
                arrivalTimeText: arr.time,
                durationText: duration,
                stopsText: stopsText,
                flightStatusText: flightStatusEnum.uiTitle,
                flightStatusColorHex: flightStatusEnum.badgeColorHex,
                showStatus: shouldShowStatus
            )
        }

        // =====================================================
        // 2️⃣ SUMMARY FLIGHT (cho UI cũ – lấy flight đầu)
        // =====================================================
        let summaryFlight = flights.first

        // =====================================================
        // 3️⃣ BOOKING / PAYMENT INFO
        // =====================================================
        let bookingDateText = formatBookingDate(dto.bookingDate)
        let totalText = formatTotalAmount(dto.totalAmount, currencyCode: dto.currencyCode)
        let paymentStatus = dto.paymentStatus ?? .unknown
       // let bookingStatusEnum = BookingStatus(rawValue: dto.status ?? "") ?? .unknown
        let bookingStatusEnum = dto.status ?? .unknown


        // =====================================================
        // 4️⃣ BUTTON LOGIC
        // =====================================================
        let showContinuePaymentButton: Bool
        let showViewDetailsButton: Bool

        let showCancelBookingButton =
            dto.cancelAllowed &&
            paymentStatus == .paid &&
            bookingStatusEnum == .confirm

        let showPendingCancelBanner = dto.pendingToCancel ?? false

        switch paymentStatus {
        case .paid:
            showContinuePaymentButton = false
            showViewDetailsButton = true

        case .unpaid:
            showContinuePaymentButton = dto.pendingToPayment || paymentStatus == .unpaid
            showViewDetailsButton = false

        case .refunding, .refunded:
            showContinuePaymentButton = false
            showViewDetailsButton = false

        default:
            showContinuePaymentButton = false
            showViewDetailsButton = false
        }

        // =====================================================
        // 5️⃣ RETURN CARD
        // =====================================================
        return MyBookingCardItem(
            id: dto.id,
            orderIdText: "Order ID:",
            orderCode: dto.orderId,
            paymentStatusText: paymentStatus.uiTitle,
            paymentStatusColorHex: paymentStatus.uiColorHex,
            bookedDateLabel: "Booked Date:",
            bookedDateText: bookingDateText,

            // Summary flight (UI cũ)
            airlineName: summaryFlight?.airlineName ?? "",
            airlineLogoURL: summaryFlight?.airlineLogoURL,
            originCode: summaryFlight?.originCode ?? "",
            originCity: summaryFlight?.originCity ?? "",
            destinationCode: summaryFlight?.destinationCode ?? "",
            destinationCity: summaryFlight?.destinationCity ?? "",
            departureTimeText: summaryFlight?.departureTimeText ?? "",
            departureDateText: summaryFlight?.departureDateText ?? "",
            arrivalTimeText: summaryFlight?.arrivalTimeText ?? "",
            arrivalDateText: summaryFlight?.arrivalDateText ?? "",
            durationText: summaryFlight?.durationText ?? "",
            stopsText: summaryFlight?.stopsText ?? "",

            bookingStatusText: bookingStatusEnum.uiTitle,
            bookingStatusColorHex: bookingStatusEnum.badgeColorHex,
            totalAmountText: totalText,

            showContinuePaymentButton: showContinuePaymentButton,
            showViewDetailsButton: showViewDetailsButton,
            showCancelBookingButton: showCancelBookingButton,
            showPendingCancelBanner: showPendingCancelBanner,

            // SOURCE OF TRUTH
            flights: flights
        )
    }

    // =====================================================
    // MARK: - Helpers
    // =====================================================

    private static func formatBookingDate(_ raw: String) -> String {
        let input = DateFormatter()
        input.locale = Locale(identifier: "en_US_POSIX")
        input.timeZone = TimeZone(secondsFromGMT: 0)
        input.dateFormat = "yyyy-MM-dd'T'HH:mm:ss.SSSSSSZ"

        let output = DateFormatter()
        output.locale = Locale(identifier: "en_US_POSIX")
        output.timeZone = TimeZone.current
        output.dateFormat = "dd MMM yyyy"

        if let d = input.date(from: raw) {
            return output.string(from: d)
        }
        return raw
    }

    private static func splitDateTime(_ raw: String?) -> (date: String, time: String) {
        guard let raw = raw else { return ("", "") }
        let trimmed = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return ("", "") }

        let parts = trimmed.split(separator: "T", maxSplits: 1)
        let datePart = parts.first.map(String.init) ?? ""
        var timePart = parts.count == 2 ? String(parts[1]) : ""

        if let idx = timePart.firstIndex(where: { $0 == "+" || $0 == "-" || $0 == "Z" }) {
            timePart = String(timePart[..<idx])
        }

        var dateText = datePart
        if !datePart.isEmpty {
            let inFmt = DateFormatter()
            inFmt.locale = Locale(identifier: "en_US_POSIX")
            inFmt.timeZone = TimeZone(secondsFromGMT: 0)
            inFmt.dateFormat = "yyyy-MM-dd"

            if let d = inFmt.date(from: datePart) {
                let outFmt = DateFormatter()
                outFmt.locale = Locale(identifier: "en_US_POSIX")
                outFmt.timeZone = TimeZone.current
                outFmt.dateFormat = "dd MMM yyyy"
                dateText = outFmt.string(from: d)
            }
        }

        let tTrim = timePart.trimmingCharacters(in: .whitespacesAndNewlines)
        let timeText = tTrim.count >= 5 ? String(tTrim.prefix(5)) : tTrim

        return (dateText, timeText)
    }

    private static func formatDuration(_ minutes: Int) -> String {
        let h = minutes / 60
        let m = minutes % 60
        if h == 0 { return "\(m)m" }
        if m == 0 { return "\(h)h" }
        return "\(h)h \(m)m"
    }

    private static func formatTotalAmount(_ totalAmount: String, currencyCode: String) -> String {
        if let amount = Double(totalAmount) {
            return PriceUtils.formatPrice(currencyCode: currencyCode, amount: amount)
        }
        return totalAmount
    }
}
