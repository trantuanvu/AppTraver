//
//  ResetPasswordRequest.swift
//  Eluxia
//
//  Created by admin on 25/8/25.
//

import Foundation

struct ResetPasswordRequest: Codable {
    let email: String
    let oldPassword: String
    let newPassword: String
    let confirmNewPassword: String
}
