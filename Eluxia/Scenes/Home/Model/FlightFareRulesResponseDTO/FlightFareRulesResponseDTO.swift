//
//  FlightFareRulesResponseDTO.swift
//  Eluxia
//
//  Created by admin on 12/10/25.
//


// FlightFareRulesResponseDTO.swift
import Foundation

struct FlightFareRulesResponseDTO: Decodable {
    let isSuccess: Bool
    let message: String?
    let data: [FareRuleSegmentDTO]
}

struct FareRuleSegmentDTO: Decodable {
    let originAirport: AirportDetailDTO
    let destinationAirport: AirportDetailDTO
    let ruleDetailResList: [FareRuleDetailDTO]
}

struct FareRuleDetailDTO: Decodable {
    let Category: String
    let Rules: String
}
