//
//  LogoutResponse.swift
//  Eluxia
//
//  Created by admin on 2/1/26.
//



// LogoutResponse.swift

import Foundation

struct LogoutResponse: Decodable {
    let data: String
    let code: String
    let message: String
    let localizedMessage: String
    let currentTime: Int64
    let traceId: String
    let success: Bool
}
