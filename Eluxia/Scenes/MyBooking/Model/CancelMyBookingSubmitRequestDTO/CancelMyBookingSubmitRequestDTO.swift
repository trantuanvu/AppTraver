//
//  CancelMyBookingSubmitRequestDTO.swift
//  Eluxia
//
//  Created by admin on 4/12/25.
//

import Foundation

struct CancelMyBookingSubmitRequestDTO: Encodable {
    let bookingId: String
    let itineraries: [CancelMyBookingSubmitItineraryDTO]
    let reason: String
}

struct CancelMyBookingSubmitItineraryDTO: Encodable {
    let id: String               // itinerary id
    let passengerIds: [String]   // list passenger id được chọn
}
