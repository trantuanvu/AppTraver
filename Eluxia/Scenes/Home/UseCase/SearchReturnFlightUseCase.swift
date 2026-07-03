//
//  SearchReturnFlightUseCase.swift
//  Eluxia
//
//  Created by admin on 9/10/25.
//

import Foundation


struct SearchReturnFlightUseCase {
    private let repo: ReturnFlightRepository

    init(repo: ReturnFlightRepository = ReturnFlightRepositoryImpl()) {
        self.repo = repo
    }

    /// Trả về SearchData cho chiều về (INBOUND)
    func execute(searchId: String,
                 outboundFlightId: String,
                 returnDateString: String?) async throws -> SearchData {
        let req = SearchReturnFlightRequest(
            searchId: searchId,
            flightId: outboundFlightId,
            returnDate: returnDateString
        )
        return try await repo.searchReturnFlights(req)
    }
}
