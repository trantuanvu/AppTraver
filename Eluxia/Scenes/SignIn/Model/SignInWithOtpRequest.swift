//
//  SignInWithOtpRequest.swift
//  Eluxia
//
//  Created by admin on 21/8/25.
//

import Foundation
struct SignInWithOtpRequest: Encodable {
    let email: String
    let otpCode: String
}
