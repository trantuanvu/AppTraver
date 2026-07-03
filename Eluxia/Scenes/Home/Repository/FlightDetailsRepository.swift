//
//  FlightDetailsRepository.swift
//  Eluxia
//
//  Created by admin on 10/10/25.
//

import Foundation


public enum ItineraryType: String, Codable {
    case outbound = "OUTBOUND"
    case inbound  = "INBOUND"
}

protocol FlightDetailsRepository {
    func fetchDetails(
        flightId: String,
        searchId: String,
        itineraryType: ItineraryType
    ) async throws -> [FlightDetailDTO]
}

struct FlightDetailsRepositoryImpl: FlightDetailsRepository {
    func fetchDetails(
        flightId: String,
        searchId: String,
        itineraryType: ItineraryType
    ) async throws -> [FlightDetailDTO] {

        // encode query parts
        let qFlightId = flightId.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? flightId
        let qSearchId = searchId.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? searchId
        let qItin = itineraryType.rawValue

        // giữ đúng style Resource<T> như Airport
        let resource = Resource<FlightDetailsResponseDTO>(
            path: "flight/api/flight/details?flightId=\(qFlightId)&searchId=\(qSearchId)&itineraryType=\(qItin)",
            method: .get,
            authorized: true   // đổi true nếu endpoint cần token
        )

        let res = try await APIService.shared.request(resource)
        guard res.isSuccess else {
            throw APIError.custom(res.message ?? "Unknown error")
        }
        return res.data
    }
}
