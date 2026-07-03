//
//  TicketCardData.swift
//  Eluxia
//
//  Created by admin on 14/10/25.
//


// TicketCardData.swift
import Foundation

struct TicketCardData: Identifiable, Hashable {
    let id: String

    let airlineLogo: String
    let airlineName: String
    let airlineAgency: String
    let cabinName: String

    let departureDateText: String
    let departureTimeText: String
    let departureCity: String
    let departureCode: String

    let arrivalDateText: String
    let arrivalTimeText: String
    let arrivalCity: String
    let arrivalCode: String

    let stops: Int
    let durationText: String
    let avgPriceText: String?
}

// Mapper từ UpPriceItemDTO → TicketCardData
extension TicketCardData {
    init(from dto: UpPriceItemDTO) {
        self.id = dto.id

        // logo + name
        let logo = dto.airlineItinerary?.iconLink
            ?? dto.airlineItinerary?.airlineInfos?.first?.iconLink
            ?? ""
        let name = dto.airlineItinerary?.airlineInfos?.first?.name
            ?? dto.airlineItinerary?.airlineInfos?.first?.airlineAgency
            ?? "—"

        self.airlineLogo   = logo
        self.airlineName   = name
        self.airlineAgency = "" // không cần thiết, để rỗng
        self.cabinName     = dto.cabinName ?? "Economy"

        // time/date
        let dep = TicketCardData.parseISO(dto.departureDateTime)
        let arr = TicketCardData.parseISO(dto.arrivalDateTime)
        self.departureDateText = TicketCardData.fmt(dep, "dd MMM yyyy")
        self.departureTimeText = TicketCardData.fmt(dep, "HH:mm")
        self.departureCity     = dto.originAirport.cityName ?? ""
        self.departureCode     = dto.originAirport.airportCode

        self.arrivalDateText   = TicketCardData.fmt(arr, "dd MMM yyyy")
        self.arrivalTimeText   = TicketCardData.fmt(arr, "HH:mm")
        self.arrivalCity       = dto.destinationAirport.cityName ?? ""
        self.arrivalCode       = dto.destinationAirport.airportCode

        self.stops = dto.stops

        let mins = dto.totalDuration ?? max(0, Int(arr.timeIntervalSince(dep) / 60))
        self.durationText = TicketCardData.hm(mins)

        let perPax = Double(dto.avgPrice) ?? (Double(dto.totalPrice) ?? 0)
        self.avgPriceText = PriceUtils.formatPrice(currencyCode: dto.currency, amount: perPax)
    }

    // helpers
    private static func parseISO(_ s: String) -> Date {
        let f = ISO8601DateFormatter()
        f.formatOptions = [.withInternetDateTime, .withColonSeparatorInTime]
        return f.date(from: s) ?? Date()
    }
    private static func fmt(_ d: Date, _ p: String) -> String {
        let f = DateFormatter()
        f.locale = Locale(identifier: "en_US_POSIX")
        f.dateFormat = p
        return f.string(from: d)
    }
    private static func hm(_ minutes: Int) -> String {
        let h = minutes / 60, m = minutes % 60
        if h > 0 && m > 0 { return "\(h)h \(m)m" }
        if h > 0 { return "\(h)h" }
        return "\(m)m"
    }
}
