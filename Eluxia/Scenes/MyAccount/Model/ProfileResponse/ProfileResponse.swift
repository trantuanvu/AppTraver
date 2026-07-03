//
//  ProfileResponse.swift
//  Eluxia
//
//  Created by admin on 31/5/26.
//

import Foundation


struct ProfileResponseData: Codable {

    let id: String
    let title: String?
    let name: String?
    let firstName: String?
    let lastName: String?
    let email: String?
    let countryCode: String?
    let areaCode: String?
    let phoneNumber: String?
    let phoneCountryCode: String?
    let postCode: String?
    let isActive: Bool
    let lastLogin: String?
    let emailVerified: Bool
    let avatarId: String?
    let avatarUrl: String?
    let defaultCountry: String?
    let defaultPhoneCountry: String?
    let hasPassword: Bool
    let hasAppleConnect: Bool
}

struct ProfileResponse: Codable {

    let data: ProfileResponseData?

    let code: String
    let message: String?
    let actionRequired: String?
    let localizedMessage: String?
    let errors: [APIErrorDetail]?

    let currentTime: Int64
    let traceId: String
    let success: Bool
}

extension ProfileResponse {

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
