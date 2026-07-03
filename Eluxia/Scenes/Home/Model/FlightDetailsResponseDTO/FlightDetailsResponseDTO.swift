//
//  FlightDetailsResponseDTO.swift
//  Eluxia
//
//  Created by admin on 10/10/25.
//

import Foundation

struct FlightDetailsResponseDTO: Decodable {
    let isSuccess: Bool
    let message: String?
    let data: [FlightDetailDTO]
}

struct FlightDetailDTO: Decodable {
    let departureTime: String           // ISO: 2025-10-17T08:55:00
    let arrivalTime: String

    let originAirport: AirportDetailDTO
    let destinationAirport: AirportDetailDTO

    let airlineName: String
    let iconLink: String?
    let cabinName: String?
    let flightNumber: String?
    let equipment: String?
    let duration: Int?                  // phút
    let checkingBaggage: BaggageDTO?
    let cabinBaggage: BaggageDTO?
    let stops: Int?
    let stopQuantityInfo: [String]?     // backend hiện trả mảng string

    let marketingCarrierCode: String?
    let marketingFlightNumber: String?
    let operatingCarrierCode: String?
    let layover: Int?
}

struct AirportDetailDTO: Decodable {
    let airportCode: String
    let airportName: String
    let cityName: String
}

struct BaggageDTO: Decodable {
    let type: String?
    let value: String?
}
