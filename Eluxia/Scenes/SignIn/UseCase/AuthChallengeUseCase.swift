//
//  AuthChallengeUseCase.swift
//  Eluxia
//
//  Created by admin on 16/12/25.
//

import Foundation

// UseCase để gọi API xác thực và xử lý logic
class AuthChallengeUseCase {
    private let apiService: APIService
    private let repository: AuthChallengeRepository

    init(apiService: APIService) {
        self.apiService = apiService
        self.repository = AuthChallengeRepository(apiService: apiService)
    }

    // Hàm gọi API để lấy challenge cho deviceId
    func getChallenge(for deviceId: String) async throws -> AuthChallengeResponse {
        let path = "auth/devices/\(deviceId)/challenge"
        let resource = Resource<AuthChallengeResponse>(
            path: path,
            method: .post,   // Sử dụng POST
            body: nil,       // Không cần body
            authorized: false // Không cần xác thực
        )

        return try await apiService.request(resource, useAuthen: true) // Gọi API xác thực
    }
    
    // API MỚI – DÙNG CHO TOKEN REFRESH
       func getChallengeNew() async throws -> AuthChallengeResponse {
           return try await repository.fetchChallengeNew()
       }
    
}
