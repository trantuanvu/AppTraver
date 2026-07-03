//
//  Journey.swift
//  Eluxia
//
//  Created by admin on 5/10/25.
//
// FlightSearchRequestModels.swift
import Foundation

// 🔧 UPDATED: journey đơn, có arrivalDateTime (optional)
struct Journey: Encodable {
    let departureDateTime: String                // ISO8601Z
    let originAirportCode: String
    let destinationAirportCode: String
    let arrivalDateTime: String?                 // nil cho OneWay
}

// 🔧 UPDATED: thay passengerQuantities -> passengerInfo
struct PassengerInfo: Encodable {
    let adult: Int
    let child: Int
    let infant: Int
}

struct SearchFlightRequest: Encodable {
    let journey: Journey
    let passengerInfo: PassengerInfo
    let cabinClass: String
    let airTripType: String // "OneWay" | "Return"
    let isDirectFlight: Bool?
    let clientId: String
}
