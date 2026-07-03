//
//  AuthDeviceSessionUseCase.swift
//  Eluxia
//
//  Created by admin on 30/12/25.
//

import Foundation
import SwiftUI


final class AuthDeviceSessionUseCase {

    private let repository: AuthDeviceSessionRepository

    init(repository: AuthDeviceSessionRepository) {
        self.repository = repository
    }

    func execute(
        challenge: String,
        deviceHash: String,
        signature: String
    ) async throws {

        let request = AuthDeviceSessionRequest(
            challenge: challenge,
            deviceHash: deviceHash,
            timestampt: Int64(Date().timeIntervalSince1970),
            signature: signature
        )

        let response = try await repository.createSession(request: request)

        // 1️⃣ save session
        let deviceId = DeviceUUIDManager.shared.uuid
        try? await DeviceSessionManager.shared.save(
            deviceId:deviceId ,sessionId: response.data.session.sessionId
        )

        // 2️⃣ save access token mới
        await TokenManager.shared.updateTokens(
            access: response.data.access.accessToken,
            refresh: nil
        )
        
        // 🔥 BẮT BUỘC verify lại
        let verified = await TokenManager.shared.getAccessToken()
        print("✅ VERIFIED TOKEN:", verified ?? "nil")
        print("PRINT TOKEN NEW :", response.data.access.accessToken)
        print("PRINT NEW SESSTION :", response.data.session.sessionId)
    }
}
