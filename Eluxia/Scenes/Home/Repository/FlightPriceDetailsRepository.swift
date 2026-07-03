//
//  FlightPriceDetailsRepository.swift
//  Eluxia
//
//  Created by admin on 12/10/25.
//


// FlightPriceDetailsRepository.swift
import Foundation

protocol FlightPriceDetailsRepository {
    func fetchPriceDetails(
        flightId: String,
        searchId: String,
        itineraryType: ItineraryType
    ) async throws -> FlightPriceDetailDataDTO
}

struct FlightPriceDetailsRepositoryImpl: FlightPriceDetailsRepository {
    func fetchPriceDetails(
        flightId: String,
        searchId: String,
        itineraryType: ItineraryType
    ) async throws -> FlightPriceDetailDataDTO {

        let qFlightId = flightId.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? flightId
        let qSearchId = searchId.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? searchId
        let qItin = itineraryType.rawValue

        let resource = Resource<FlightPriceDetailResponseDTO>(
            path: "flight/api/flight/price-detail?flightId=\(qFlightId)&searchId=\(qSearchId)&itineraryType=\(qItin)",
            method: .get,
            authorized: true
        )

        let res = try await APIService.shared.request(resource)
        guard res.isSuccess else { throw APIError.custom(res.message ?? "Unknown error") }
        return res.data
    }
}
