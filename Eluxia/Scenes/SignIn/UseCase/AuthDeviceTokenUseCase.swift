//
//  AuthDeviceTokenUseCase.swift
//  Eluxia
//
//  Created by admin on 29/12/25.
//

import Foundation



class AuthDeviceTokenUseCase {
    private let repository: AuthDeviceTokenRepository

    init(apiService: APIService) {
        self.repository = AuthDeviceTokenRepository(apiService: apiService)
    }

    func refreshToken(request: AuthDeviceTokenRefreshRequest) async throws -> AuthDeviceTokenRefreshResponse {
        return try await repository.refreshToken(request: request)
    }
}

