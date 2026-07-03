//
//  OtpCodeType.swift
//  Eluxia
//
//  Created by admin on 23/12/25.
//

import Foundation

enum OtpCodeType: String, Codable {
    case signUp = "SIGN_UP"
    case resetPassword = "RESET_PASSWORD"
    case login = "LOGIN"
}
