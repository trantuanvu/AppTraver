//
//  SendOtpRequest.swift
//  Eluxia
//
//  Created by admin on 20/8/25.
//

import Foundation

struct SendOtpRequest: Codable {
    let email: String
    let otpCodeType: String
    let emailType: String
}



