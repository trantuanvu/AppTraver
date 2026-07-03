//
//  AuthDeviceSessionRepository.swift
//  Eluxia
//
//  Created by admin on 30/12/25.
//

import Foundation



final class AuthDeviceSessionRepository {
    private let apiService: APIService

    init(apiService: APIService) {
        self.apiService = apiService
    }

    func createSession(
        request: AuthDeviceSessionRequest
    ) async throws -> AuthDeviceSessionResponse {

        let resource = Resource<AuthDeviceSessionResponse>(
            path: "auth/devices/session",
            method: .post,
            body: request,
            authorized: false
        )

        return try await apiService.request(resource, useAuthen: false)
    }
}
