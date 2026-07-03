//
//  ReturnFlightRepository.swift
//  Eluxia
//
//  Created by admin on 9/10/25.
//

import Foundation

protocol ReturnFlightRepository {
    func searchReturnFlights(_ req: SearchReturnFlightRequest) async throws -> SearchData
}

struct ReturnFlightRepositoryImpl: ReturnFlightRepository {
    func searchReturnFlights(_ req: SearchReturnFlightRequest) async throws -> SearchData {
        // POST /flight/search/return
        let resource = Resource<SearchReturnFlightResponse>(
            path: "flight/api/flight/search/return",
            method: .post,
            body: req,
            authorized: true
        )
       // let res = try await APIService.shared.request(resource)
        let res = try await APIService.shared.request(resource, useAuthen: true)
        guard res.isSuccess else { throw APIError.custom(res.message) }
        return res.data
    }
}

