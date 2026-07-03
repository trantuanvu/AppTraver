//
//  FetchFlightDetailsUseCase.swift
//  Eluxia
//
//  Created by admin on 10/10/25.
//

import Foundation


struct FetchFlightDetailsUseCase {
    private let repo: FlightDetailsRepository
    init(repo: FlightDetailsRepository = FlightDetailsRepositoryImpl()) {
        self.repo = repo
    }

    func execute(
        flightId: String,
        searchId: String,
        itineraryType: ItineraryType
    ) async throws -> [FlightItemTabDetail] {
        let dtos = try await repo.fetchDetails(
            flightId: flightId,
            searchId: searchId,
            itineraryType: itineraryType
        )
        return dtos.map(FlightDetailsUIMapper.map)
    }
}
