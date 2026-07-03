//
//
//
//// RevalidateMapper.swift
import Foundation


enum RevalidateMapper {
    // MARK: - Cached formatters
    private static let iso8601WithFrac: ISO8601DateFormatter = {
        let f = ISO8601DateFormatter()
        f.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        return f
    }()

    private static let iso8601NoFrac: ISO8601DateFormatter = {
        let f = ISO8601DateFormatter()
        f.formatOptions = [.withInternetDateTime]
        return f
    }()

    private static let plainNoZ: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "yyyy-MM-dd'T'HH:mm:ss"
        f.locale = Locale(identifier: "en_US_POSIX")
        f.timeZone = TimeZone(secondsFromGMT: 0)
        return f
    }()

    // MARK: - Helpers
    private static func parseISO(_ s: String?) -> Date? {
        guard let s = s, !s.isEmpty else { return nil }
        if let d = iso8601WithFrac.date(from: s) { return d }
        if let d = iso8601NoFrac.date(from: s)  { return d }
        return plainNoZ.date(from: s)
    }

    // MARK: - Mapping
    static func mapMoney(_ f: FareDTO?) -> Money? {
        guard let f else { return nil }
        return Money(amountBase: f.base, amountTax: f.tax, amountTotal: f.total, currency: f.currencyCode)
    }

    static func mapFareBreakdown(_ dto: FareBreakdownDTO) -> FareBreakdown {
        FareBreakdown(
            passengerType: dto.passengerType,
            quantity: dto.quantity,
            passengerFare: mapMoney(dto.passengerFare),
            baggageInfo: dto.baggageInfo,
            cabinBaggageInfo: dto.cabinBaggageInfo,
            fareBasisCodes: dto.fareBasisCodes
        )
    }

    static func mapItem(_ dto: RevalidationDetailDTO) -> RevalidationItem {
        let inferredHasBaggage = dto.fareBreakdowns.contains { !$0.baggageInfo.isEmpty }
        let hasBaggage = dto.hasBaggageExtraService ?? inferredHasBaggage
        let hasMeal = dto.hasMealExtraService ?? false

        return RevalidationItem(
            hasMealExtraService: hasMeal,
            holdAllowed: dto.holdAllowed ?? false,
            hasBaggageExtraService: hasBaggage,
            paxNameCharacterLimit: dto.paxNameCharacterLimit ?? 60,
            conversationId: dto.conversation ?? "",
            requiredFieldsToBook: [],
            totalFare: mapMoney(dto.totalFare),
            fareBreakdowns: dto.fareBreakdowns.map(mapFareBreakdown),
            extraServices: [],
            passportMandatory: dto.passportMandatory ?? false,
            valid: dto.valid ?? true,
            departureDateTime: parseISO(dto.departureDateTime)   // ✅ static OK
        )
    }

    
    static func map(envelope: RevalidateEnvelopeDTO) -> RevalidateResult {
        guard let data = envelope.data else {
            return RevalidateResult(expiredAt: Date(), items: [:])
        }
        let items = data.revalidationMap.mapValues { mapItem($0) }
        return RevalidateResult(
            expiredAt: parseISO(data.expiredAt) ?? Date(),
            items: items
        )
    }

}

