//
//  AuthChallengeResponse.swift
//  Eluxia
//
//  Created by admin on 16/12/25.
//

import Foundation

// Model để ánh xạ dữ liệu trả về từ API
struct AuthChallengeResponse: Decodable {
    let data: AuthChallengeData
    let code: String
    let currentTime: Int64
    let traceId: String
    let success: Bool
    let message: String?
    let localizedMessage: String?
}

struct AuthChallengeData: Decodable {
    let challenge: String
    let expiresIn: Int
}
