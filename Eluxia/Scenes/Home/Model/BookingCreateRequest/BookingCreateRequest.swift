//
//  BookingCreateRequest.swift
//  Eluxia
//
//  Created by admin on 31/10/25.
//

import Foundation

struct BookingInfoPayload: Encodable {
    let flightId: String
    let itineraryType: ItineraryType   // OUTBOUND / INBOUND (sẽ encode ra rawValue)
}

struct BookingCreateRequest: Encodable {
    let flightSessionId: String
    let searchId: String
    let bookingInfos: [BookingInfoPayload]
    let tripType: String               // "OneWay" | "Return"
}
