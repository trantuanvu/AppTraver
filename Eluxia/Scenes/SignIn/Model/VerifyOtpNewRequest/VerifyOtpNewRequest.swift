//
//  VerifyOtpNewRequest.swift
//  Eluxia
//
//  Created by admin on 18/12/25.
//

import Foundation

struct VerifyOtpNewRequest: Encodable {
    let otpCode: String
    let email: String
    let otpCodeType: String
}
