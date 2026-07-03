//
//  AuthChallengeRepository.swift
//  Eluxia
//
//  Created by admin on 16/12/25.
//

import Foundation

// Repository để gọi API xác thực
class AuthChallengeRepository {
    private let apiService: APIService

    init(apiService: APIService) {
        self.apiService = apiService
    }

    // Hàm gọi API để lấy challenge
    func fetchChallenge(for deviceId: String) async throws -> AuthChallengeResponse {
        let path = "auth/devices/\(deviceId)/challenge"
        let resource = Resource<AuthChallengeResponse>(
            path: path,
            method: .post,  // Sử dụng POST
            body: nil,      // Không cần body
            authorized: false // Không cần xác thực
        )

        return try await apiService.request(resource, useAuthen: true) // Gọi API xác thực
    }
    
    func fetchChallengeNew() async throws -> AuthChallengeResponse {
           let path = "auth/devices/challenge"
           let resource = Resource<AuthChallengeResponse>(
               path: path,
               method: .post,
               body: nil,
               authorized: true
           )
           return try await apiService.request(resource, useAuthen: true)
       }
}
