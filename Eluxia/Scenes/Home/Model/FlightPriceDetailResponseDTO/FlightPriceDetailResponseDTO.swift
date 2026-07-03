//
//  FlightPriceDetailResponseDTO.swift
//  Eluxia
//
//  Created by admin on 12/10/25.
//


// FlightPriceDetailResponseDTO.swift
import Foundation

struct FlightPriceDetailResponseDTO: Decodable {
    let isSuccess: Bool
    let message: String?
    let data: FlightPriceDetailDataDTO
}

struct FlightPriceDetailDataDTO: Decodable {
    let total: String
    let currency: String
    let priceDetailList: [FlightPriceDetailItemDTO]
}

struct FlightPriceDetailItemDTO: Decodable {
    let passengerCode: String
    let total: String
    let flightFare: String
    let taxAndFee: String
    let quantity: Int
    let currency: String
}
