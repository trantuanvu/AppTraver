//
//  AirportRepository.swift
//  Eluxia
//
//  Created by admin on 4/10/25.
//

import Foundation


protocol AirportRepository {
    func searchAirports(searchKey: String) async throws -> [AirportDTO]
}

struct AirportRepositoryImpl: AirportRepository {
    func searchAirports(searchKey: String) async throws -> [AirportDTO] {

        // 1️⃣ Đảm bảo token + session
        if await TokenManager.shared.getAccessToken() == nil {
            try await AuthTokenRefresher.shared.refreshToken()
        }

        // 2️⃣ Normalize input
        let q = normalizeLite(searchKey)

        // 3️⃣ Build resource
        let resource = Resource<AirportSearchResponse>(
            path: "flight/api/search/airports",
            method: .get,
            authorized: true,
            queryItems: [
                URLQueryItem(name: "searchKey", value: q)
            ]
        )

        // 4️⃣ CALL API
        let res = try await APIService.shared.request(resource, useAuthen: true)

        guard res.isSuccess else {
            throw APIError.custom(res.message ?? "Unknown error")
        }

        return res.data ?? []
    }

    private func normalizeLite(_ raw: String) -> String {
        var s = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        s = s.replacingOccurrences(of: "\\s+", with: " ", options: .regularExpression)
        if s.range(of: #"^[A-Za-z]{3}$"#, options: .regularExpression) != nil {
            s = s.uppercased()
        }
        return s
    }
}
