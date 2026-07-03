//
//  FlightFareRulesRepository.swift
//  Eluxia
//
//  Created by admin on 12/10/25.
//



// FlightFareRulesRepository.swift
import Foundation

protocol FlightFareRulesRepository {
    func fetchFareRules(flightId: String, searchId: String,itineraryType: ItineraryType) async throws -> [FareRuleSegmentDTO]
}

struct FlightFareRulesRepositoryImpl: FlightFareRulesRepository {
    func fetchFareRules(flightId: String,searchId: String,itineraryType: ItineraryType) async throws -> [FareRuleSegmentDTO] {
        let qFlightId = flightId.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? flightId
        let qSearchId = searchId.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? searchId
        let qItin    = itineraryType.rawValue

        let resource = Resource<FlightFareRulesResponseDTO>(
            path: "flight/api/flight/fare-rules?flightId=\(qFlightId)&searchId=\(qSearchId)&itineraryType=\(qItin)",
            method: .get,
            authorized: true // flip to true if your BE needs token
        )

        let res = try await APIService.shared.request(resource)
        guard res.isSuccess else {
            throw APIError.custom(res.message ?? "Unknown error")
        }
        return res.data
    }
}
