//
//  VerifyOtpRequest.swift
//  Eluxia
//
//  Created by admin on 20/8/25.
//

import Foundation

struct VerifyOtpRequest: Encodable {
    let email: String
    let code: String
    let rememberMe: Bool
}


