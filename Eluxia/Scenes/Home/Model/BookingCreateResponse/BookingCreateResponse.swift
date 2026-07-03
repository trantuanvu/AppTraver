//
//  BookingCreateResponse.swift
//  Eluxia
//
//  Created by admin on 31/10/25.
//

import Foundation

struct BookingCreateData: Decodable,Equatable {
    let bookingId: String
    let itineraryInfos: [ItineraryInfoDTO]
}

struct ItineraryInfoDTO: Decodable,Equatable {
    let id: String
    let type: ItineraryType
}

struct BookingCreateResponse: Decodable,Equatable {
    let isSuccess: Bool
    let message: String
    let data: BookingCreateData?
}
