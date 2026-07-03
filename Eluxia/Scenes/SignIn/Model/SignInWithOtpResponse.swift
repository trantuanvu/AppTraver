//
//  SignInWithOtpResponse.swift
//  Eluxia
//
//  Created by admin on 21/8/25.
//

import Foundation
struct SignInResponse: Decodable {
    let isSuccess: Bool
    let message: String
    let data: TokenData?
}

struct TokenData: Decodable {
    let accessToken: String
    let refreshToken: String
    let customer: Customer
}

struct Customer: Decodable {
    let areaCode: String?
    let avatarUrl: String?
    let countryCode: String?
    let createdAt: String
    let email: String
    let emailVerification: Bool
    let googleUserId: String?
    let isActive: Bool
    let lastLogin: String?
    let name: String
    let phoneNumber: String?
    let postCode: String?
    let updatedAt: String
}
