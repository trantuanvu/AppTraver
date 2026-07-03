//
//  SearchFlightsUseCase.swift
//  Eluxia
//
//  Created by admin on 5/10/25.
//


// SearchFlightsUseCase.swift
import Foundation
import SwiftData

struct SearchFlightsUseCase {
    let remote: FlightRemoteRepository
    let local: FlightLocalRepository

    @MainActor
    func execute(from home: HomeViewModel, ctx: ModelContext) async throws -> String {
        let req  = try FlightSearchRequestBuilder.build(from: home)
        let data = try await remote.search(req)
        let session = try local.save(data: data, from: home, ctx: ctx) // OK vì đang ở MainActor
        return session.searchId
    }
}

extension SearchFlightsUseCase {
    init() {
        self.init(remote: FlightRemoteRepositoryAPIService(),
                  local: FlightLocalRepositoryImpl())
    }
}
