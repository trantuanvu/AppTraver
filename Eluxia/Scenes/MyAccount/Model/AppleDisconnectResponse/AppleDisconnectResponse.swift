//
//  AppleDisconnectResponse.swift
//  Eluxia
//
//  Created by admin on 1/6/26.
//

import Foundation


struct AppleDisconnectResponseData: Codable {
}

struct AppleDisconnectResponse: Codable {

    let data: AppleDisconnectResponseData?

    let code: String
    let message: String?
    let actionRequired: String?
    let localizedMessage: String?
    let errors: [APIErrorDetail]?

    let currentTime: Int64
    let success: Bool
    let traceId: String
}

extension AppleDisconnectResponse {

    var displayMessage: String {

        if let firstError = errors?.first?.localizedMessage,
           !firstError.isEmpty {
            return firstError
        }

        return localizedMessage ??
               message ??
               ""
    }
}
