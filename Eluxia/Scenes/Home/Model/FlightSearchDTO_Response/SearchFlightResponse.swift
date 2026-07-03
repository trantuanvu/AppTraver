//
//  SearchFlightResponse.swift
//  Eluxia
//
//  Created by admin on 5/10/25.
//

// SearchFlightDTO.swift
// SearchFlightDTO.swift
// DTO mapping 1-1 với JSON API

// FlightSearchDTO.swift
import Foundation

struct SearchFlightResponse: Decodable {
    let isSuccess: Bool
    let message: String
    let data: SearchData?
}

struct SearchData: Decodable {
    let flightSessionId: String
    let filterInfo: FilterInfo?
    let cheapestFlight: FlightDTO?
    let flightResult: [FlightDTO]
    let searchId: String
    let expTimeInMillisecond: Int
    let sortInfos: [SortInfo]
}

struct FilterInfo: Decodable {
    let durationMax: Int
    let durationMin: Int
    let budgetMax: String
    let budgetMin: String
    let currency: String
    let stops: [FilterStop]
    let airlines: [FilterAirline]
}

struct FilterStop: Decodable {
    let name: String
    let code: String
    let cheapestPrice: String
    let currency: String
}

struct FilterAirline: Decodable {
    let name: String
    let code: String
    let cheapestPrice: String
    let currency: String
}

struct SortInfo: Decodable {
    let code: String
    let title: String
}

struct FlightDTO: Decodable, Identifiable {
    let id: String

    struct AirlineItinerary: Decodable {
        let iconLink: String?
        let airlineInfos: [AirlineInfo]
    }
    struct AirlineInfo: Decodable {
        let name: String
        let code: String
        let iconLink: String?
        let airlineAgency: String?
        let agencyCode: String?
    }
    struct Airport: Decodable {
        let airportCode: String
        let airportName: String
        let cityName: String
    }

    let airlineItinerary: AirlineItinerary
    let originAirport: Airport
    let destinationAirport: Airport

    let departureDateTime: String
    let arrivalDateTime: String

    let cabinType: String?
    let cabinName: String?

    // GIỮ nguyên string như API
    let avgPrice: String?
    let totalPrice: String
    let currency: String

    let stops: Int
    let stopType: String
    let totalDuration: Int

    let fareType: String?
    let reschedulable: Bool?
    let refundable: Bool?
    let itineraryType: String?
    let selected: Bool?
}
