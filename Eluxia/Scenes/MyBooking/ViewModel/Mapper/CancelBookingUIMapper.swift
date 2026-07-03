

//  CancelBookingUIMapper.swift
//  Eluxia
//
import Foundation

enum CancelBookingUIMapper {

    static func map(
        _ dto: CancelMyBookingDataDTO,
        currencyCode: String? = "USD"
    ) -> CancelBookingScreenModel {

        let flights = dto.itineraries.map {
            mapItinerary($0, currencyCode: currencyCode)
        }

        return CancelBookingScreenModel(
            bookingId: dto.bookingId,
            bookingCode: dto.bookingCode,
            flights: flights
        )
    }

    // MARK: - itinerary mapper
    private static func mapItinerary(
        _ it: CancelMyBookingItineraryDTO,
        currencyCode: String?
    ) -> CancelBookingFlightItem {

        let airlineName = it.airlines.airlineInfos.first?.name ?? ""
        let logoURL = it.airlines.iconLink

        let originCode = it.originAirport.airportCode
        let originCity = it.originAirport.cityName

        let destCode = it.destinationAirport.airportCode
        let destCity = it.destinationAirport.cityName

        // ⏰ Dùng splitDateTime mới: "04 Dec 2025" + "15:25"
        let dep = splitDateTime(it.departureTime)
        let arr = splitDateTime(it.arrivalTime)

        let durationText = formatDuration(it.duration)
        let stopsText = it.stops == 0 ? "Direct" : "\(it.stops) stop"

        // Tag "Depart" / "Return"
        let segmentText: String = {
            switch it.stopType.uppercased() {
            case "DEPART": return "Depart"
            case "RETURN": return "Return"
            default:       return it.stopType
            }
        }()

        let passengers = it.passengers.map { mapPassenger($0, currencyCode: currencyCode) }

        return CancelBookingFlightItem(
            id: it.id,
            bookingCode: it.bookingCode,
            itineraryType: it.itineraryType,
            airlineName: airlineName,
            airlineLogoURL: logoURL,
            originCode: originCode,
            originCity: originCity,
            destinationCode: destCode,
            destinationCity: destCity,
            departureDateText: dep.date,   // "04 Dec 2025"
            departureTimeText: dep.time,   // "15:25"
            arrivalDateText: arr.date,
            arrivalTimeText: arr.time,
            durationText: durationText,
            stopsText: stopsText,
            segmentText: segmentText,
            cancelAllowed: it.cancelAllowed,
            isSelected: false,
            passengers: passengers
        )
    }

    // MARK: - passenger mapper
    private static func mapPassenger(
        _ p: CancelMyBookingPassengerDTO,
        currencyCode: String?
    ) -> CancelBookingPassengerItem {

        let feeValue    = Double(p.cancelFee) ?? 0
        let refundValue = Double(p.estimateRefundAmount) ?? 0

        let feeText     = formatAmount(p.cancelFee, currencyCode: currencyCode)
        let refundText  = formatAmount(p.estimateRefundAmount, currencyCode: currencyCode)

        return CancelBookingPassengerItem(
            id: p.id,
            fullName: p.fullName,
            title: p.title,
            typeCode: p.type,
            typeText: passengerTypeText(p.type),
            cancelFee: feeValue,
            estimateRefund: refundValue,
            cancelFeeText: feeText,
            estimateRefundText: refundText,
            status: p.status,
            cancelAllowed: p.cancelAllowed,
            isSelected: false
        )
    }

    // MARK: - Date / Time helpers (giống style MyBooking / FlightDetails)

    /// "2025-12-04T15:25:00+07:00" / "2025-12-04T15:25:00"
    /// → ("04 Dec 2025", "15:25")
    private static func splitDateTime(_ raw: String) -> (date: String, time: String) {
        let trimmed = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return ("", "") }

        // 1) Cắt trước & sau 'T'
        let parts = trimmed.split(separator: "T", maxSplits: 1)
        let datePart = parts.first.map(String.init) ?? ""
        var timePart = parts.count == 2 ? String(parts[1]) : ""

        // 2) Cắt bỏ timezone: +07:00, -03:00, Z,...
        if let idx = timePart.firstIndex(where: { $0 == "+" || $0 == "-" || $0 == "Z" }) {
            timePart = String(timePart[..<idx])
        }

        // 3) Parse date "yyyy-MM-dd" → "dd MMM yyyy"
        var dateText = datePart
        if !datePart.isEmpty {
            let inFmt = DateFormatter()
            inFmt.calendar = Calendar(identifier: .gregorian)
            inFmt.locale   = Locale(identifier: "en_US_POSIX")
            inFmt.timeZone = TimeZone(secondsFromGMT: 0)
            inFmt.dateFormat = "yyyy-MM-dd"

            if let d = inFmt.date(from: datePart) {
                let outFmt = DateFormatter()
                outFmt.calendar = Calendar(identifier: .gregorian)
                outFmt.locale   = Locale(identifier: "en_US_POSIX") // "Dec", "Nov",…
                outFmt.timeZone = TimeZone.current
                outFmt.dateFormat = "dd MMM yyyy"
                dateText = outFmt.string(from: d)
            }
        }

        // 4) Time: "HH:mm" từ "HH:mm:ss"
        let tTrim = timePart.trimmingCharacters(in: .whitespacesAndNewlines)
        let timeText: String
        if tTrim.count >= 5 {
            timeText = String(tTrim.prefix(5))     // "15:25"
        } else {
            timeText = tTrim
        }

        return (dateText, timeText)
    }

    private static func formatDuration(_ minutes: Int) -> String {
        let h = minutes / 60
        let m = minutes % 60
        if h == 0 { return "\(m)m" }
        if m == 0 { return "\(h)h" }
        return "\(h)h \(m)m"
    }

    private static func passengerTypeText(_ type: String) -> String {
        switch type {
        case "ADT": return "Adult"
        case "CHD": return "Child"
        case "INF": return "Infant"
        default: return type
        }
    }

    private static func formatAmount(_ raw: String, currencyCode: String?) -> String {
        guard let amount = Double(raw) else { return raw }
        if let code = currencyCode {
            return PriceUtils.formatPrice(currencyCode: code, amount: amount)
        }
        return raw
    }
}
