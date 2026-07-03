//
//  FlightRemoteRepository.swift
//  Eluxia
//
//  Created by admin on 5/10/25.
//

// FlightRemoteRepository.swift

import Foundation

protocol FlightRemoteRepository {
    func search(_ req: SearchFlightRequest) async throws -> SearchData
}

final class FlightRemoteRepositoryAPIService: FlightRemoteRepository {
    func search(_ req: SearchFlightRequest) async throws -> SearchData {
        // NOTE: baseURL đã có "api/" → path chỉ "flight/search"
        
        // 1️⃣ Đảm bảo token + session
        if await TokenManager.shared.getAccessToken() == nil {
                   try await AuthTokenRefresher.shared.refreshToken()
               }
        
        // 2️⃣ Build resource
               let resource = Resource<SearchFlightResponse>(
                   path: "flight/api/flight/search",
                   method: .post,
                   body: req,
                   authorized: true // endpoint yêu cầu auth
               )
    
        // 3️⃣ Request với useAuthen = true
        let res = try await APIService.shared.request(resource, useAuthen: true)
        
        guard res.isSuccess, let data = res.data else {
            throw APIError.custom(res.message)
        }
        return data
    }
}
