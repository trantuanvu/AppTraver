//
//  SendOtpResponse.swift
//  Eluxia
//
//  Created by admin on 18/12/25.
//

import Foundation

struct SendOtpResponse: Codable {
    let data: String
    let code: String
    let currentTime: Int64
    let traceId: String
    let success: Bool
}
