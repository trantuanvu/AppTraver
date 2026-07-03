//
//  AuthDeviceTokenRepository.swift
//  Eluxia
//
//  Created by admin on 29/12/25.
//

import Foundation

class AuthDeviceTokenRepository {
    private let apiService: APIService

    init(apiService: APIService) {
        self.apiService = apiService
    }

    func refreshToken(request: AuthDeviceTokenRefreshRequest) async throws -> AuthDeviceTokenRefreshResponse {
        let path = "auth/devices/token/refresh"
        let resource = Resource<AuthDeviceTokenRefreshResponse>(
            path: path,
            method: .post,
            body: request,
            authorized: false
        )
        return try await apiService.request(resource, useAuthen: true)
    }
}
