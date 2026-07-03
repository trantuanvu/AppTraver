////
////  ConfirmBookingMapper.swift
////  Eluxia
////
////  Created by admin on 9/2/26.
////
//
//
//
//import Foundation
//
//@MainActor
//enum ConfirmBookingMapper {
//
//    /// Map flightSummary + flightSegments sang TicketTypeModel
////    static func mapTickets(from bookingData: ConfirmBookingData) -> [TicketTypeModel] {
////
////        guard let summaries = bookingData.flightSummary else { return [] }
////
////        var tickets: [TicketTypeModel] = []
////
////        for summary in summaries {
////
////            // Lấy flight segment chính (outbound / first)
////            guard let segment = summary.flightSegments?.first else { continue }
////
////            // Hành lý từ flightSegments
////            let cabinBag = formatBaggage(segmentCabinBaggage(segment: segment, passengers: bookingData.passengers))
////            let checkedBag = formatBaggage(segmentCheckingBaggage(segment: segment, passengers: bookingData.passengers))
////
////            // Departure / Arrival
////            let depDate = formatDateFromString(segment.departureTime)
////            let depTime = formatTimeFromString(segment.departureTime)
////            let arrDate = formatDateFromString(segment.arrivalTime)
////            let arrTime = formatTimeFromString(segment.arrivalTime)
////
////            // Airline info
////            let airlineName = airlineDisplayName(summary.airlines?.airlineInfos)
////            let logoURL = sanitizeLogoURL(summary.airlines?.iconLink) ?? "defaultLogoURL"
////
////            // Stops
////            let stopsText: String = {
////                switch segment.stops ?? 0 {
////                case 0: return "Direct"
////                case 1: return "1 stop"
////                default: return "\(segment.stops ?? 0) stops"
////                }
////            }()
////
////            tickets.append(
////                TicketTypeModel(
////                    id: summary.bookingCode ?? summary.originAirport?.airportCode ?? UUID().uuidString,
////                    title: airlineName,
////                    pricePerPax: 0, // nếu muốn giá thì lấy từ bookingPriceDetail.priceDetails
////                    currency: bookingData.bookingPriceDetail?.currencyCode ?? "USD",
////                    cabinBaggage: cabinBag,
////                    cabinName: segmentCabinName(segment: segment),
////                    checkedBaggage: checkedBag,
////                    reschedulable: false,
////                    refundable: false,
////                    flightId: summary.bookingCode,
////                    iconLink: logoURL,
////                    departDateText: depDate,
////                    departTimeText: depTime,
////                    arriveDateText: arrDate,
////                    arriveTimeText: arrTime,
////                    departCity: summary.originAirport?.cityName ?? "",
////                    departCode: summary.originAirport?.airportCode ?? "",
////                    arriveCity: summary.destinationAirport?.cityName ?? "",
////                    arriveCode: summary.destinationAirport?.airportCode ?? "",
////                    stops: stopsText,
////                    stopDurationText: hm(segment.duration ?? 0),
////                    avgPriceText: "", // muốn hiển thị giá per pax thì map từ bookingPriceDetail
////                    totalPrice: bookingData.bookingPriceDetail?.totalAmount ?? 0,
////                    totalPax: bookingData.passengers?.count ?? 0
////                )
////            )
////        }
////
////        return tickets
////    }
//    
//    
//    // =========================================================
//        // MARK: - PUBLIC
//        // =========================================================
//
//        /// ⚠️ GIỮ NGUYÊN: map TicketTypeModel thuần (KHÔNG CÓ leg)
//        static func mapTickets(from bookingData: ConfirmBookingData) -> [TicketTypeModel] {
//
//            guard let summaries = bookingData.flightSummary else { return [] }
//            var tickets: [TicketTypeModel] = []
//
//            for summary in summaries {
//
//                guard let segment = summary.flightSegments?.first else { continue }
//
//                let cabinBag = formatBaggage(
//                    segmentCabinBaggage(segment: segment, passengers: bookingData.passengers)
//                )
//                let checkedBag = formatBaggage(
//                    segmentCheckingBaggage(segment: segment, passengers: bookingData.passengers)
//                )
//
//                let depDate = formatDateFromString(segment.departureTime)
//                let depTime = formatTimeFromString(segment.departureTime)
//                let arrDate = formatDateFromString(segment.arrivalTime)
//                let arrTime = formatTimeFromString(segment.arrivalTime)
//
//                let airlineName = airlineDisplayName(summary.airlines?.airlineInfos)
//                let logoURL = sanitizeLogoURL(summary.airlines?.iconLink) ?? "defaultLogoURL"
//
//                let stopsText: String = {
//                    switch segment.stops ?? 0 {
//                    case 0: return "Direct"
//                    case 1: return "1 stop"
//                    default: return "\(segment.stops ?? 0) stops"
//                    }
//                }()
//
//                tickets.append(
//                    TicketTypeModel(
//                        id: summary.bookingCode
//                            ?? summary.originAirport?.airportCode
//                            ?? UUID().uuidString,
//                        title: airlineName,
//                        pricePerPax: 0,
//                        currency: bookingData.bookingPriceDetail?.currencyCode ?? "USD",
//                        cabinBaggage: cabinBag,
//                        cabinName: segmentCabinName(segment: segment),
//                        checkedBaggage: checkedBag,
//                        reschedulable: false,
//                        refundable: false,
//                        flightId: summary.bookingCode,
//                        iconLink: logoURL,
//                        departDateText: depDate,
//                        departTimeText: depTime,
//                        arriveDateText: arrDate,
//                        arriveTimeText: arrTime,
//                        departCity: summary.originAirport?.cityName ?? "",
//                        departCode: summary.originAirport?.airportCode ?? "",
//                        arriveCity: summary.destinationAirport?.cityName ?? "",
//                        arriveCode: summary.destinationAirport?.airportCode ?? "",
//                        stops: stopsText,
//                        stopDurationText: hm(segment.duration ?? 0),
//                        avgPriceText: "",
//                        totalPrice: bookingData.bookingPriceDetail?.totalAmount ?? 0,
//                        totalPax: bookingData.passengers?.count ?? 0
//                    )
//                )
//            }
//
//            return tickets
//        }
//
//        /// ✅ HÀM MỚI – DÙNG RIÊNG CHO PAYMENT / RESUME
//        /// 👉 Map THẲNG ra SelectedCard (CÓ leg)
//        static func mapSelectedCards(from bookingData: ConfirmBookingData) -> [SelectedCard] {
//
//            guard let summaries = bookingData.flightSummary else { return [] }
//            var result: [SelectedCard] = []
//
//            for summary in summaries {
//
//                guard let segment = summary.flightSegments?.first else { continue }
//
//                // 🔑 XÁC ĐỊNH LEG DUY NHẤT ĐÚNG:
//                // outbound  → depart
//                // inbound   → return_
//                let leg: LegMode? = {
//                    switch summary.itineraryType {
//                    case .outbound: return .depart
//                    case .inbound:  return .return_
//                    default:        return nil
//                    }
//                }()
//
//                let ticket = mapSingleTicket(
//                    summary: summary,
//                    segment: segment,
//                    bookingData: bookingData
//                )
//
//                result.append(
//                    SelectedCard(card: ticket, leg: leg)
//                )
//            }
//
//            return result
//        }
//
//        // =========================================================
//        // MARK: - PRIVATE HELPERS
//        // =========================================================
//
//        /// Map 1 summary → TicketTypeModel (tách riêng cho sạch)
//        private static func mapSingleTicket(
//            summary: FlightSummary,
//            segment: FlightSegment1,
//            bookingData: ConfirmBookingData
//        ) -> TicketTypeModel {
//
//            let cabinBag = formatBaggage(
//                segmentCabinBaggage(segment: segment, passengers: bookingData.passengers)
//            )
//            let checkedBag = formatBaggage(
//                segmentCheckingBaggage(segment: segment, passengers: bookingData.passengers)
//            )
//
//            let depDate = formatDateFromString(segment.departureTime)
//            let depTime = formatTimeFromString(segment.departureTime)
//            let arrDate = formatDateFromString(segment.arrivalTime)
//            let arrTime = formatTimeFromString(segment.arrivalTime)
//
//            let airlineName = airlineDisplayName(summary.airlines?.airlineInfos)
//            let logoURL = sanitizeLogoURL(summary.airlines?.iconLink) ?? "defaultLogoURL"
//
//            let stopsText: String = {
//                switch segment.stops ?? 0 {
//                case 0: return "Direct"
//                case 1: return "1 stop"
//                default: return "\(segment.stops ?? 0) stops"
//                }
//            }()
//
//            return TicketTypeModel(
//                id: summary.bookingCode
//                    ?? summary.originAirport?.airportCode
//                    ?? UUID().uuidString,
//                title: airlineName,
//                pricePerPax: 0,
//                currency: bookingData.bookingPriceDetail?.currencyCode ?? "USD",
//                cabinBaggage: cabinBag,
//                cabinName: segmentCabinName(segment: segment),
//                checkedBaggage: checkedBag,
//                reschedulable: false,
//                refundable: false,
//                flightId: summary.bookingCode,
//                iconLink: logoURL,
//                departDateText: depDate,
//                departTimeText: depTime,
//                arriveDateText: arrDate,
//                arriveTimeText: arrTime,
//                departCity: summary.originAirport?.cityName ?? "",
//                departCode: summary.originAirport?.airportCode ?? "",
//                arriveCity: summary.destinationAirport?.cityName ?? "",
//                arriveCode: summary.destinationAirport?.airportCode ?? "",
//                stops: stopsText,
//                stopDurationText: hm(segment.duration ?? 0),
//                avgPriceText: "",
//                totalPrice: bookingData.bookingPriceDetail?.totalAmount ?? 0,
//                totalPax: bookingData.passengers?.count ?? 0
//            )
//        }
//    
//    
//    
//    
//    
//
//    // MARK: - Helpers
//
//    private static func segmentCabinBaggage(segment: FlightSegment1, passengers: [Passenger]?) -> String? {
//        // Tìm cabin baggage trong ExtraDetail của passengers nếu có
//        for pax in passengers ?? [] {
//            if let extra = pax.extraDetails?.first(where: { $0.orgAirportCode == segment.originAirport?.airportCode && $0.desAirportCode == segment.destinationAirport?.airportCode }) {
//                if let cabin = extra.cabinBaggage, !cabin.isEmpty { return cabin }
//            }
//        }
//        return nil
//    }
//
//    private static func segmentCheckingBaggage(segment: FlightSegment1, passengers: [Passenger]?) -> String? {
//        for pax in passengers ?? [] {
//            if let extra = pax.extraDetails?.first(where: { $0.orgAirportCode == segment.originAirport?.airportCode && $0.desAirportCode == segment.destinationAirport?.airportCode }) {
//                if let check = extra.checkingBaggage, !check.isEmpty { return check }
//            }
//        }
//        return nil
//    }
//
//    private static func segmentCabinName(segment: FlightSegment1) -> String {
//        return "Economy" // hiện tại API chỉ có Economy, map trực tiếp
//    }
//
//    private static func formatBaggage(_ raw: String?) -> String {
//        guard let value = raw?.trimmingCharacters(in: .whitespacesAndNewlines), !value.isEmpty else { return "—" }
//
//        let up = value.uppercased()
//        if up == "SB" { return "Small bag only" }
//        if up.hasSuffix("KG") { return "1 x \(value.lowercased())/person" }
//
//        switch up {
//        case "0PC": return "Not included"
//        case "1PC": return "1 bag included"
//        case "2PC": return "2 bags included"
//        default: return value
//        }
//    }
//
//    private static func airlineDisplayName(_ infos: [AirlineInfo]?) -> String {
//        guard let infos = infos, !infos.isEmpty else { return "Unknown Airline" }
//
//        let names = infos.compactMap { info in
//            let n = (info.name ?? info.airlineAgency ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
//            return n.isEmpty ? nil : n
//        }
//
//        let baseName = names.isEmpty ? "Unknown Airline" : names.joined(separator: ", ")
//        guard let first = infos.first else { return baseName }
//
//        let code = (first.code ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
//        let agencyCode = (first.agencyCode ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
//        let agencyName = (first.airlineAgency ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
//
//        if !agencyName.isEmpty, !agencyCode.isEmpty, !code.isEmpty, code != agencyCode {
//            return "\(baseName) (Operated by \(agencyName))"
//        }
//        return baseName
//    }
//
//    private static func formatDateFromString(_ dateTime: String?) -> String {
//        guard let dateTime = dateTime else { return "" }
//        let datePart = dateTime.split(separator: "T")[0]
//        let formatter = DateFormatter()
//        formatter.dateFormat = "yyyy-MM-dd"
//        if let date = formatter.date(from: String(datePart)) {
//            formatter.dateFormat = "dd MMM yyyy"
//            return formatter.string(from: date)
//        }
//        return ""
//    }
//
//    private static func formatTimeFromString(_ dateTime: String?) -> String {
//        guard let dateTime = dateTime else { return "" }
//        let timePart = dateTime.split(separator: "T")[1]
//        let formatter = DateFormatter()
//        formatter.dateFormat = "HH:mm:ss"
//        if let time = formatter.date(from: String(timePart)) {
//            formatter.dateFormat = "HH:mm"
//            return formatter.string(from: time)
//        }
//        return ""
//    }
//
//    private static func hm(_ minutes: Int) -> String {
//        let h = minutes / 60
//        let m = minutes % 60
//        if h > 0 && m > 0 { return "\(h)h \(String(format: "%02d", m))m" }
//        if h > 0 { return "\(h)h" }
//        return "\(m)m"
//    }
//
//    private static func sanitizeLogoURL(_ raw: String?) -> String? {
//        guard var s = raw?.trimmingCharacters(in: .whitespacesAndNewlines), !s.isEmpty else { return nil }
//        if s.contains("\\/") { s = s.replacingOccurrences(of: "\\/", with: "/") }
//        if s.hasPrefix("//") { s = "https:" + s }
//        else if s.hasPrefix("http://") { s = s.replacingOccurrences(of: "http://", with: "https://") }
//        else if !s.hasPrefix("https://") { s = "https://" + s }
//        return s
//    }
//}








import Foundation

@MainActor
enum ConfirmBookingMapper {
    
    
    /// Map flightSummary + flightSegments sang SelectedCard
    static func mapSelectedCards(from bookingData: ConfirmBookingData) -> [SelectedCard] {
        guard let summaries = bookingData.flightSummary else { return [] }
        var result: [SelectedCard] = []

        for summary in summaries {
            guard let segment = summary.flightSegments?.first else { continue }

            let leg: LegMode? = {
                switch summary.itineraryType {
                case .outbound: return .depart
                case .inbound:  return .return_
                default:        return nil
                }
            }()

            let ticket = mapSingleTicket(summary: summary, segment: segment, bookingData: bookingData)
            result.append(SelectedCard(card: ticket, leg: leg))
        }

        return result
    }

    // MARK: - Map 1 ticket
    private static func mapSingleTicket(
        summary: FlightSummary,
        segment: FlightSegment1,
        bookingData: ConfirmBookingData
    ) -> TicketTypeModel {

        let cabinBag = formatBaggage(segmentCabinBaggage(segment: segment, passengers: bookingData.passengers))
        let checkedBag = formatBaggage(segmentCheckingBaggage(segment: segment, passengers: bookingData.passengers))

        let depDate = formatDateFromString(segment.departureTime)
        let depTime = formatTimeFromString(segment.departureTime)
        let arrDate = formatDateFromString(segment.arrivalTime)
        let arrTime = formatTimeFromString(segment.arrivalTime)

        let airlineName = airlineDisplayName(summary.airlines?.airlineInfos)
        let logoURL = sanitizeLogoURL(summary.airlines?.iconLink) ?? "defaultLogoURL"

        let stopsText: String = {
            switch segment.stops ?? 0 {
            case 0: return "Direct"
            case 1: return "1 stop"
            default: return "\(segment.stops ?? 0) stops"
            }
        }()

        return TicketTypeModel(
            id: summary.bookingCode ?? UUID().uuidString,
            title: airlineName,
            pricePerPax: 0,
            currency: bookingData.bookingPriceDetail?.currencyCode ?? "USD",
            cabinBaggage: cabinBag,
            cabinName: "Economy",
            checkedBaggage: checkedBag,
            reschedulable: false,
            refundable: false,
            flightId: summary.bookingCode,
            iconLink: logoURL,
            departDateText: depDate,
            departTimeText: depTime,
            arriveDateText: arrDate,
            arriveTimeText: arrTime,
            departCity: summary.originAirport?.cityName ?? "",
            departCode: summary.originAirport?.airportCode ?? "",
            arriveCity: summary.destinationAirport?.cityName ?? "",
            arriveCode: summary.destinationAirport?.airportCode ?? "",
            stops: stopsText,
            stopDurationText: hm(segment.duration ?? 0),
            avgPriceText: "",
            totalPrice: bookingData.bookingPriceDetail?.totalAmount ?? 0,
            totalPax: bookingData.passengers?.count ?? 0
        )
    }

    // MARK: - Helpers
    private static func segmentCabinBaggage(segment: FlightSegment1, passengers: [Passenger]?) -> String? {
        for pax in passengers ?? [] {
            if let extra = pax.extraDetails?.first(where: { $0.orgAirportCode == segment.originAirport?.airportCode && $0.desAirportCode == segment.destinationAirport?.airportCode }) {
                if let cabin = extra.cabinBaggage, !cabin.isEmpty { return cabin }
            }
        }
        return nil
    }

    private static func segmentCheckingBaggage(segment: FlightSegment1, passengers: [Passenger]?) -> String? {
        for pax in passengers ?? [] {
            if let extra = pax.extraDetails?.first(where: { $0.orgAirportCode == segment.originAirport?.airportCode && $0.desAirportCode == segment.destinationAirport?.airportCode }) {
                if let check = extra.checkingBaggage, !check.isEmpty { return check }
            }
        }
        return nil
    }

    private static func formatBaggage(_ raw: String?) -> String {
        guard let value = raw?.trimmingCharacters(in: .whitespacesAndNewlines), !value.isEmpty else { return "—" }
        switch value.uppercased() {
        case "SB": return "Small bag only"
        case "0PC": return "Not included"
        case "1PC": return "1 bag included"
        case "2PC": return "2 bags included"
        default: return value
        }
    }

    private static func airlineDisplayName(_ infos: [AirlineInfo]?) -> String {
        guard let infos = infos, !infos.isEmpty else { return "Unknown Airline" }
        let names = infos.compactMap { $0.name ?? $0.airlineAgency }
        return names.joined(separator: ", ")
    }

    private static func formatDateFromString(_ dateTime: String?) -> String {
        guard let dateTime = dateTime else { return "" }
        return String(dateTime.prefix(10)) // yyyy-MM-dd
    }

    private static func formatTimeFromString(_ dateTime: String?) -> String {
        guard let dateTime = dateTime else { return "" }
        let parts = dateTime.split(separator: "T")
        return parts.count > 1 ? String(parts[1].prefix(5)) : ""
    }

    private static func hm(_ minutes: Int) -> String {
        let h = minutes / 60
        let m = minutes % 60
        if h > 0 && m > 0 { return "\(h)h \(m)m" }
        if h > 0 { return "\(h)h" }
        return "\(m)m"
    }

    private static func sanitizeLogoURL(_ raw: String?) -> String? {
        guard var s = raw?.trimmingCharacters(in: .whitespacesAndNewlines), !s.isEmpty else { return nil }
        if s.contains("\\/") { s = s.replacingOccurrences(of: "\\/", with: "/") }
        if s.hasPrefix("//") { s = "https:" + s }
        else if s.hasPrefix("http://") { s = s.replacingOccurrences(of: "http://", with: "https://") }
        else if !s.hasPrefix("https://") { s = "https://" + s }
        return s
    }
}






//

