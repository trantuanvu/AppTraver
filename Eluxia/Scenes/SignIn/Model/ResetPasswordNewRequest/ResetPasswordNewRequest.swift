//
//  ResetPasswordNewRequest.swift
//  Eluxia
//
//  Created by admin on 24/12/25.
//

import Foundation
struct ResetPasswordNewRequest: Encodable {
    let email: String
    let newPassword: String
    let confirmNewPassword: String 
}
