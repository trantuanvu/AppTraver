//
//  AuthDeviceRepository.swift
//  Eluxia
//
//  Created by admin on 2/1/26.
//

import Foundation
// AuthDeviceRepository.swift

protocol AuthDeviceRepository {
    func logoutDevice() async throws
}

// AuthDeviceRepositoryImpl.swift

struct AuthDeviceRepositoryImpl: AuthDeviceRepository {

    func logoutDevice() async throws {
        let resource = Resource<LogoutResponse>(
            path: "auth/devices/logout",
            method: .post,
            authorized: false // ✅ cần access token + device session
        )

        let response = try await APIService.shared.request(resource, useAuthen: true)

        guard response.success else {
            throw APIError.custom(response.localizedMessage)
        }
    }
}
