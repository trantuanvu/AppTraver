//
//  GoogleLoginResponse.swift
//  Eluxia
//
//  Created by admin on 20/12/25.
//

import Foundation

struct GoogleLoginResponseData: Codable {
    let accessToken: String
    let tokenType: String
    let expiresIn: Int
    let userId: String
    let userName: String
    let userEmail: String
}

struct GoogleLoginResponse: Codable {
    let data: GoogleLoginResponseData?
    let code: String
    let message: String?          // ⚠️ optional
    let localizedMessage: String? // ⚠️ optional
    let errors: [APIErrorDetail]?
    let currentTime: Int64
    let traceId: String
    let success: Bool
}


extension GoogleLoginResponse {
    var displayMessage: String {
        if let firstError = errors?.first?.localizedMessage, !firstError.isEmpty {
            return firstError
        }
        return localizedMessage ?? message ?? ""
    }
}
