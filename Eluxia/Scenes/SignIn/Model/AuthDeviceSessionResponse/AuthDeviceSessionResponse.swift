//
//  AuthDeviceSessionResponse.swift
//  Eluxia
//
//  Created by admin on 30/12/25.
//

import Foundation

struct AuthDeviceSessionResponse: Decodable {
    let data: AuthDeviceSessionData
    let code: String
    let message: String
    let localizedMessage: String
    let success: Bool
}

struct AuthDeviceSessionData: Decodable {
    let session: DeviceSessionInfo
    let access: AccessTokenInfo
}

struct DeviceSessionInfo: Decodable {
    let sessionId: String
    let expiresIn: Int
}

struct AccessTokenInfo: Decodable {
    let accessToken: String
    let tokenType: String
    let expiresIn: Int
}
