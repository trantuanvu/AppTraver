//
//  AuthDeviceTokenRefreshRequest.swift
//  Eluxia
//
//  Created by admin on 29/12/25.
//

import Foundation

// Request refresh token
struct AuthDeviceTokenRefreshRequest: Encodable {
    let sessionId: String
    let challenge: String
    let timestamp: Int64
    let signature: String
}
