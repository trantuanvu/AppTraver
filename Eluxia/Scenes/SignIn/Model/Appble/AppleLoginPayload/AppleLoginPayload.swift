//
//
//import Foundation
//
//struct AppleLoginPayload: Encodable {
//
//    // MARK: - API REQUIRED
//
//    let accessToken: String
//
//    let scope: String
//
//    let tokenType: String
//
//    let idToken: String
//
//    let refreshToken: String
//
//    // MARK: - EXTRA INFO
//    let authorizationCode: String
//
//    let userId: String
//
//    let email: String
//
//    let fullName: String
//}



//
//  AppleLoginPayload.swift
//  Eluxia
//

import Foundation

struct AppleLoginPayload: Codable {

    let accessToken: String
    let scope: String
    let tokenType: String
    let idToken: String
    let refreshToken: String

    let authorizationCode: String

    let userId: String
    let email: String
    let fullName: String
}
