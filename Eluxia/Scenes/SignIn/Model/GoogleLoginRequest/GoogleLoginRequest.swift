//
//  GoogleLoginRequest.swift
//  Eluxia
//
//  Created by admin on 20/12/25.
//

import Foundation



struct GoogleLoginRequest: Codable {
    let accessToken: String
    let scope: String = "openid email profile"
    let tokenType: String = "Bearer"
    let idToken: String
}
