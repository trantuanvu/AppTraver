//
//  AuthDeviceRegisterRepository.swift
//  Eluxia
//
//  Created by admin on 17/12/25.
//

import Foundation

class AuthDeviceRegisterRepository {

    private let apiService: APIService

    init(apiService: APIService) {
        self.apiService = apiService
    }

    func registerDevice(
        deviceId: String,
        body: AuthDeviceRegisterRequest
    ) async throws -> AuthDeviceRegisterResponse {

        let path = "auth/devices/\(deviceId)/register"

        let resource = Resource<AuthDeviceRegisterResponse>(
            path: path,
            method: .post,
            body: body,
            authorized: false
        )

        return try await apiService.request(resource, useAuthen: false)
    }
}
