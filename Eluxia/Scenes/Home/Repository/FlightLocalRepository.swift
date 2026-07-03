

import Foundation
import SwiftData

// MARK: - Filter & Sort

public struct FlightFilter {
    public var segmentIndex: Int? = nil             // 0=Depart, 1=Return
    public var airlineCodes: Set<String> = []       // "VJ","VN",...
    public var stopTypes: Set<String> = []          // "Direct","OneStop",...
    public var durationRange: ClosedRange<Int>? = nil   // minutes
    public var budgetRange: ClosedRange<Double>? = nil  // price
    public var depBuckets: Set<Int> = []            // 0:[0-6),1:[6-12),2:[12-18),3:[18-24)
    public var arrBuckets: Set<Int> = []

    public init() {}
}

public enum FlightSort {
    case lowestPrice, fastest, earliestDep, latestDep, earliestArr, latestArr
}

// MARK: - Protocol

protocol FlightLocalRepository {
    @MainActor
    func save(data: SearchData, from home: HomeViewModel, ctx: ModelContext) throws -> SDSearchSession
    func fetchFlights(sessionId: String, filter: FlightFilter, sort: FlightSort, ctx: ModelContext) throws -> [SDFlight]
}

// MARK: - Impl

final class FlightLocalRepositoryImpl: FlightLocalRepository {

    // Server sends "yyyy-MM-dd'T'HH:mm:ss" (no timezone)
    private let localDateTime: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "yyyy-MM-dd'T'HH:mm:ss"
        f.timeZone = .current
        f.locale = Locale(identifier: "en_US_POSIX")
        return f
    }()

    // Helpers
    private func toDouble(_ s: String?) -> Double? {
        guard let s, !s.isEmpty else { return nil }
        return Double(s)
    }

    // MARK: - Save

    @MainActor
    func save(data: SearchData, from home: HomeViewModel, ctx: ModelContext) throws -> SDSearchSession {
        // Xoá session cũ theo searchId (capture hằng số trước khi vào #Predicate)
        let sid = data.searchId
        let fdOld = FetchDescriptor<SDSearchSession>(predicate: #Predicate { $0.searchId == sid })
        if let old = try ctx.fetch(fdOld).first {
            ctx.delete(old)
            try ctx.save()
        }

        // expAt = now + TTL (ms)
        let ttlMs = data.expTimeInMillisecond        // theo bạn: luôn > 0
        let expAt = Date().addingTimeInterval(TimeInterval(ttlMs) / 1000.0)

        // Tạo session
        let session = SDSearchSession(
            searchId: data.searchId,
            flightSessionId: data.flightSessionId,
            tripType: nil,
            originCode: nil,
            destinationCode: nil,
            departDate: nil,
            returnDate: nil,
            adt: nil,
            chd: nil,
            inf: nil,
            currency: data.cheapestFlight?.currency ?? data.flightResult.first?.currency,
            expTTLms: ttlMs,
            expAt: expAt
        )
        ctx.insert(session)

        // Mirror FilterInfo (convert String -> Double)
        if let fi = data.filterInfo {
            let sfi = SDFilterInfo(
                durationMax: fi.durationMax,
                durationMin: fi.durationMin,
                budgetMax: toDouble(fi.budgetMax),
                budgetMin: toDouble(fi.budgetMin),
                currency: fi.currency,
                session: session
            )
            ctx.insert(sfi)

            for st in fi.stops {
                let s = SDFilterStop(
                    name: st.name,
                    code: st.code,
                    cheapestPrice: toDouble(st.cheapestPrice),
                    currency: st.currency,
                    filterInfo: sfi
                )
                ctx.insert(s)
                sfi.stops.append(s)
            }

            for al in fi.airlines {
                let a = SDFilterAirline(
                    name: al.name,
                    code: al.code,
                    cheapestPrice: toDouble(al.cheapestPrice),
                    currency: al.currency,
                    filterInfo: sfi
                )
                ctx.insert(a)
                sfi.airlines.append(a)
            }

            session.filterInfo = sfi
        }

        // Sort infos
        for s in data.sortInfos {
            let item = SDSortInfo(code: s.code, title: s.title, session: session)
            ctx.insert(item)
            session.sortInfos.append(item)
        }

        // Flights (cheapest + result, không trùng id)
        var list = data.flightResult
        if let cheapest = data.cheapestFlight, !list.contains(where: { $0.id == cheapest.id }) {
            list.insert(cheapest, at: 0)
        }

        var seen = Set<String>()
        var saved = 0

        for dto in list where seen.insert(dto.id).inserted {
            guard
                let dep = localDateTime.date(from: dto.departureDateTime),
                let arr = localDateTime.date(from: dto.arrivalDateTime)
            else { continue }

            let depH = Calendar.current.component(.hour, from: dep)
            let arrH = Calendar.current.component(.hour, from: arr)

            // OUTBOUND=0, INBOUND=1
            let segIdx: Int = (dto.itineraryType?.uppercased() == "INBOUND") ? 1 : 0

            // ✅ JOIN airline names
            let infos = dto.airlineItinerary.airlineInfos
            let joinedNames = infos.compactMap { $0.name.trimmingCharacters(in: .whitespacesAndNewlines) }
                                  .filter { !$0.isEmpty }
                                  .joined(separator: ", ")

            let primary = infos.first
            let airlineName: String = {
                if !joinedNames.isEmpty { return joinedNames }
                if let agency = primary?.airlineAgency, !agency.isEmpty { return agency }
                return primary?.code ?? ""
            }()

            let totalPriceValue = Double(dto.totalPrice) ?? 0
            let avgPriceValue   = dto.avgPrice.flatMap { Double($0) }   // Double?
            let fareTypeValue   = dto.fareType ?? ""
            let flight = SDFlight(
                id: dto.id,
                searchId: data.searchId,
                airlineName: airlineName,
                airlineCode: primary?.code ?? "",
                airlineIconLink: primary?.iconLink,
                itineraryIconLink: dto.airlineItinerary.iconLink,
                airlineAgency: primary?.airlineAgency,
                airlineAgencyCode: primary?.agencyCode,
                fromCode: dto.originAirport.airportCode,
                fromCity: dto.originAirport.cityName,
                toCode: dto.destinationAirport.airportCode,
                toCity: dto.destinationAirport.cityName,
                depart: dep,
                arrive: arr,
                departHour: depH,
                arriveHour: arrH,
                totalPrice: totalPriceValue,              // ✅ parsed Double
                avgPrice: avgPriceValue,                  // ✅ parsed Double?
                currency: dto.currency,
                totalDuration: dto.totalDuration,
                stops: dto.stops,
                stopType: dto.stopType,
                cabinType: dto.cabinType,
                cabinName: dto.cabinName,
                fareType: dto.fareType!,
                reschedulable: dto.reschedulable ?? false,
                refundable: dto.refundable ?? false,
                selected: dto.selected ?? false,
                itineraryType: dto.itineraryType,
                segmentIndex: segIdx,
                session: session
            )
            ctx.insert(flight)
            session.flights.append(flight)
            saved += 1
        }


        try ctx.save()
        // ✅ FIX: in đúng khoá
        print("💾 Saved session \(session.searchId) — flights: \(saved)")

        return session
    }

    // MARK: - Fetch (không dùng #Predicate cho SDFlight để tránh lỗi compiler)

    func fetchFlights(
        sessionId: String,
        filter: FlightFilter,
        sort: FlightSort,
        ctx: ModelContext
    ) throws -> [SDFlight] {

        // 1) Lấy session trước bằng predicate đơn giản theo id
        let sid = sessionId
        let sDesc = FetchDescriptor<SDSearchSession>(predicate: #Predicate { $0.searchId == sid })
        guard let session = try ctx.fetch(sDesc).first else {
            return []
        }

        // 2) Lấy flights từ relationship (tránh #Predicate với optional relationship)
        var results = Array(session.flights)

        // 3) Filter trong bộ nhớ
        if let seg = filter.segmentIndex {
            results = results.filter { $0.segmentIndex == seg }
        }
        if let r = filter.durationRange {
            results = results.filter { r.contains($0.totalDuration) }
        }
        // test-4
//        if let r = filter.budgetRange {
//            results = results.filter { r.contains($0.totalPrice) }
//        }
        if let r = filter.budgetRange {
            results = results.filter {
                let price = $0.avgPrice ?? $0.totalPrice
                return r.contains(price)
            }
        }
        if !filter.airlineCodes.isEmpty {
            results = results.filter { filter.airlineCodes.contains($0.airlineCode) }
        }
        if !filter.stopTypes.isEmpty {
            results = results.filter { filter.stopTypes.contains($0.stopType) }
        }
        if !filter.depBuckets.isEmpty {
            results = results.filter {
                let b = ($0.departHour < 6 ? 0 : ($0.departHour < 12 ? 1 : ($0.departHour < 18 ? 2 : 3)))
                return filter.depBuckets.contains(b)
            }
        }
        if !filter.arrBuckets.isEmpty {
            results = results.filter {
                let b = ($0.arriveHour < 6 ? 0 : ($0.arriveHour < 12 ? 1 : ($0.arriveHour < 18 ? 2 : 3)))
                return filter.arrBuckets.contains(b)
            }
        }

        // 4) Sort trong bộ nhớ (ổn định & đủ cho UI)
        //test-4
        switch sort {
        case .lowestPrice:
           // results.sort { $0.totalPrice < $1.totalPrice }
            results.sort {
                ($0.avgPrice ?? $0.totalPrice)
                <
                ($1.avgPrice ?? $1.totalPrice)
            }
            //test-4
//        case .fastest:
//            results.sort {
//                $0.totalDuration == $1.totalDuration
//                ? $0.totalPrice < $1.totalPrice
//                : $0.totalDuration < $1.totalDuration
//            }
        case .fastest:
            results.sort {
                if $0.totalDuration == $1.totalDuration {

                    let l = $0.avgPrice ?? $0.totalPrice
                    let r = $1.avgPrice ?? $1.totalPrice

                    return l < r
                }

                return $0.totalDuration < $1.totalDuration
            }
        case .earliestDep:
            results.sort { $0.depart < $1.depart }
        case .latestDep:
            results.sort { $0.depart > $1.depart }
        case .earliestArr:
            results.sort { $0.arrive < $1.arrive }
        case .latestArr:
            results.sort { $0.arrive > $1.arrive }
        }

        return results
    }
}
