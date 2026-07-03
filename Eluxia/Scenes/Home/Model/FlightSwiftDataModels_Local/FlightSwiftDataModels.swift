




//
//  FlightLocalModels.swift
//  Eluxia
//

import Foundation
import SwiftData

// MARK: - Session

@Model
public final class SDSearchSession {
    @Attribute(.unique) public var searchId: String      // ✅ đúng tên API
    public var flightSessionId: String
    public var tripType: String?                         // "OneWay"/"Return" (tuỳ bạn có set hay không)

    public var originCode: String?
    public var destinationCode: String?
    public var departDate: Date?
    public var returnDate: Date?

    public var adt: Int?
    public var chd: Int?
    public var inf: Int?

    public var currency: String?
    public var expTTLms: Int                             // TTL ms từ server
    public var expAt: Date                               // now + TTL

    public var filterInfo: SDFilterInfo?
    public var sortInfos: [SDSortInfo] = []
    public var flights: [SDFlight] = []

    public init(
        searchId: String,
        flightSessionId: String,
        tripType: String? = nil,
        originCode: String? = nil,
        destinationCode: String? = nil,
        departDate: Date? = nil,
        returnDate: Date? = nil,
        adt: Int? = nil,
        chd: Int? = nil,
        inf: Int? = nil,
        currency: String? = nil,
        expTTLms: Int,
        expAt: Date
    ) {
        self.searchId = searchId
        self.flightSessionId = flightSessionId
        self.tripType = tripType
        self.originCode = originCode
        self.destinationCode = destinationCode
        self.departDate = departDate
        self.returnDate = returnDate
        self.adt = adt
        self.chd = chd
        self.inf = inf
        self.currency = currency
        self.expTTLms = expTTLms
        self.expAt = expAt
    }
}

// MARK: - Filter mirror (optional)

@Model
public final class SDFilterInfo {
    public var durationMax: Int
    public var durationMin: Int
    public var budgetMax: Double?        // lưu dạng Double cho dễ query
    public var budgetMin: Double?
    public var currency: String?
    public var stops: [SDFilterStop] = []
    public var airlines: [SDFilterAirline] = []

    @Relationship(deleteRule: .nullify, inverse: \SDSearchSession.filterInfo)
    public var session: SDSearchSession?

    public init(durationMax: Int, durationMin: Int, budgetMax: Double?, budgetMin: Double?,currency: String?, session: SDSearchSession?) {
        self.durationMax = durationMax
        self.durationMin = durationMin
        self.budgetMax = budgetMax
        self.budgetMin = budgetMin
        self.currency = currency
        self.session = session
    }
}

@Model
public final class SDFilterStop {
    public var name: String
    public var code: String
    public var cheapestPrice: Double?
    public var currency: String

    @Relationship(deleteRule: .nullify, inverse: \SDFilterInfo.stops)
    public var filterInfo: SDFilterInfo?

    public init(name: String, code: String, cheapestPrice: Double?, currency: String, filterInfo: SDFilterInfo?) {
        self.name = name
        self.code = code
        self.cheapestPrice = cheapestPrice
        self.currency = currency
        self.filterInfo = filterInfo
    }
}

@Model
public final class SDFilterAirline {
    public var name: String
    public var code: String
    public var cheapestPrice: Double?
    public var currency: String

    @Relationship(deleteRule: .nullify, inverse: \SDFilterInfo.airlines)
    public var filterInfo: SDFilterInfo?

    public init(name: String, code: String, cheapestPrice: Double?, currency: String, filterInfo: SDFilterInfo?) {
        self.name = name
        self.code = code
        self.cheapestPrice = cheapestPrice
        self.currency = currency
        self.filterInfo = filterInfo
    }
}

// MARK: - Sort (optional)

@Model
public final class SDSortInfo {
    public var code: String
    public var title: String

    @Relationship(deleteRule: .nullify, inverse: \SDSearchSession.sortInfos)
    public var session: SDSearchSession?

    public init(code: String, title: String, session: SDSearchSession?) {
        self.code = code
        self.title = title
        self.session = session
    }
}

// MARK: - Flight

@Model
public final class SDFlight {
    @Attribute(.unique) public var id: String
    public var searchId: String
    public var airlineName: String
    public var airlineCode: String
    public var airlineIconLink: String?
    public var itineraryIconLink: String?
    public var airlineAgency: String?
    public var airlineAgencyCode: String?

    public var fromCode: String
    public var fromCity: String
    public var toCode: String
    public var toCity: String

    public var depart: Date
    public var arrive: Date
    public var departHour: Int
    public var arriveHour: Int

    public var totalPrice: Double             // đã convert từ String
    public var avgPrice: Double?              // đã convert từ String
    public var currency: String

    public var totalDuration: Int
    public var stops: Int
    public var stopType: String

    public var cabinType: String?
    public var cabinName: String?
    public var fareType: String

    public var reschedulable: Bool
    public var refundable: Bool
    public var selected: Bool

    public var itineraryType: String?         // "OUTBOUND"/"INBOUND"
    public var segmentIndex: Int              // 0=Depart, 1=Return

    @Relationship(deleteRule: .cascade, inverse: \SDSearchSession.flights)
    public var session: SDSearchSession?

    public init(
        id: String,
        searchId: String,
        airlineName: String,
        airlineCode: String,
        airlineIconLink: String?,
        itineraryIconLink: String?,
        airlineAgency: String?,
        airlineAgencyCode: String?,
        fromCode: String,
        fromCity: String,
        toCode: String,
        toCity: String,
        depart: Date,
        arrive: Date,
        departHour: Int,
        arriveHour: Int,
        totalPrice: Double,
        avgPrice: Double?,
        currency: String,
        totalDuration: Int,
        stops: Int,
        stopType: String,
        cabinType: String?,
        cabinName: String?,
        fareType: String,
        reschedulable: Bool,
        refundable: Bool,
        selected: Bool,
        itineraryType: String?,
        segmentIndex: Int,
        session: SDSearchSession?
    ) {
        self.id = id
        self.searchId = searchId 
        self.airlineName = airlineName
        self.airlineCode = airlineCode
        self.airlineIconLink = airlineIconLink
        self.itineraryIconLink = itineraryIconLink
        self.airlineAgency = airlineAgency
        self.airlineAgencyCode = airlineAgencyCode
        self.fromCode = fromCode
        self.fromCity = fromCity
        self.toCode = toCode
        self.toCity = toCity
        self.depart = depart
        self.arrive = arrive
        self.departHour = departHour
        self.arriveHour = arriveHour
        self.totalPrice = totalPrice
        self.avgPrice = avgPrice
        self.currency = currency
        self.totalDuration = totalDuration
        self.stops = stops
        self.stopType = stopType
        self.cabinType = cabinType
        self.cabinName = cabinName
        self.fareType = fareType
        self.reschedulable = reschedulable
        self.refundable = refundable
        self.selected = selected
        self.itineraryType = itineraryType
        self.segmentIndex = segmentIndex
        self.session = session
    }
}
