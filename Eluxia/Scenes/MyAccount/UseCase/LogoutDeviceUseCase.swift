//
//  LogoutDeviceUseCase.swift
//  Eluxia
//
//  Created by admin on 2/1/26.
//

import Foundation

// LogoutDeviceUseCase.swift

final class LogoutDeviceUseCase {

    private let repository: AuthDeviceRepository

    init(repository: AuthDeviceRepository = AuthDeviceRepositoryImpl()) {
        self.repository = repository
    }

    func execute() async throws {
        try await repository.logoutDevice()
        // ✅ clear local sau khi server OK
        await DeviceSessionManager.shared.clearSessionOnly()
        await TokenManager.shared.clearTokens()
    }
}
