//
//  FlightSearchHistoryRepository.swift
//  Eluxia
//
//  Created by admin on 4/10/25.
//

import Foundation


protocol FlightSearchHistoryRepository {
    func getHistory() async throws -> FlightSearchHistoryResponse
}

struct FlightSearchHistoryRepositoryImpl: FlightSearchHistoryRepository {
    func getHistory() async throws -> FlightSearchHistoryResponse {
        
        // 1️⃣ Đảm bảo token + session
        if await TokenManager.shared.getAccessToken() == nil {
                   try await AuthTokenRefresher.shared.refreshToken()
               }
        
        let resource = Resource<FlightSearchHistoryResponse>(
            path: "flight/api/flight/search/history",
            method: .get,
            authorized: true // ⇐ nếu endpoint public, đổi về false
        )
       // return try await APIService.shared.request(resource)
        return try await APIService.shared.request(resource, useAuthen: true)
    }
}
