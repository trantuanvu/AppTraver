//
//  AppleLoginResponse.swift
//  Eluxia
//
//  Created by admin on 25/5/26.
//


import Foundation

struct AppleLoginResponseData: Codable {

    let accessToken: String
    let tokenType: String
    let expiresIn: Int
    let userId: String
    let userName: String
    let userEmail: String
}

struct AppleLoginResponse: Codable {

    let data: AppleLoginResponseData?
    let code: String
    let message: String?
    let localizedMessage: String?
    let errors: [APIErrorDetail]?
    let currentTime: Int64
    let traceId: String
    let success: Bool
}

extension AppleLoginResponse {

    var displayMessage: String {

        if let firstError = errors?.first?.localizedMessage,
           !firstError.isEmpty {

            return firstError
        }

        return localizedMessage ?? message ?? ""
    }
}
