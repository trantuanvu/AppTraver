//
//  UpPriceResponseDTO.swift
//  Eluxia
//
//  Created by admin on 14/10/25.
//


import Foundation

struct UpPriceResponseDTO: Decodable {
    let isSuccess: Bool
    let message: String?
    let data: [UpPriceItemDTO]
}

struct UpPriceItemDTO: Decodable {
    let id: String
    let airlineItinerary: AirlineItineraryDTO?
    let originAirport: AirportInfoDTO
    let destinationAirport: AirportInfoDTO
    let departureDateTime: String
    let arrivalDateTime: String
    let cabinType: String?
    let cabinName: String?
    let avgPrice: String
    let totalPrice: String
    let currency: String
    let stops: Int
    let stopType: String?
    let totalDuration: Int?
    let fareType: String?
    let reschedulable: Bool
    let refundable: Bool
    let itineraryType: String
    let checkingBaggage: PaxBaggageDTO?
    let cabinBaggage: PaxBaggageDTO?
    let totalPax: Int?
    let selected: Bool?
}

struct AirlineItineraryDTO: Decodable {
    let iconLink: String?
    let airlineInfos: [AirlineInfoDTO]?
}

struct AirlineInfoDTO: Decodable {
    let name: String?
    let code: String?
    let iconLink: String?
    let airlineAgency: String?
    let agencyCode: String?
}

struct AirportInfoDTO: Decodable {
    let airportCode: String
    let airportName: String?
    let cityName: String?
}

struct PaxBaggageDTO: Decodable {
    let type: String?
    let value: String?
}
