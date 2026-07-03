//
//  AuthDeviceRegisterResponse.swift
//  Eluxia
//
//  Created by admin on 17/12/25.
//

import Foundation

struct AuthDeviceRegisterResponse: Decodable {
    let data: AuthDeviceRegisterData
    let code: String
    let currentTime: Int
    let traceId: String
    let success: Bool
}

struct AuthDeviceRegisterData: Decodable {
    let session: AuthSession
    let access: AuthAccess
}

struct AuthSession: Decodable {
    let sessionId: String
    let expiresIn: Int
}

struct AuthAccess: Decodable {
    let accessToken: String
    let tokenType: String
    let expiresIn: Int
}
