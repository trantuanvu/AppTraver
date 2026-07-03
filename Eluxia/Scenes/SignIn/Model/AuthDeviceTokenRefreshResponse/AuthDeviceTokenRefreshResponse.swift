//
//  AuthDeviceTokenRefreshResponse.swift
//  Eluxia
//
//  Created by admin on 29/12/25.
//

import Foundation

struct AuthDeviceTokenRefreshResponse: Decodable {
    let data: AuthDeviceTokenData
    let code: String
    let message: String
    let localizedMessage: String
    let currentTime: Int64
    let traceId: String
    let success: Bool
}

struct AuthDeviceTokenData: Decodable {
    let accessToken: String
    let tokenType: String
    let expiresIn: Int
}
