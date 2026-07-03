//
//  VerifyOtpNewResponseData.swift
//  Eluxia
//
//  Created by admin on 18/12/25.
//

import Foundation


struct VerifyOtpNewResponseData: Codable {
    let accessToken: String?
    let tokenType: String?
    let expiresIn: Int
    let userId: String
    let userName: String
    let userEmail: String
    let isOtpMatching: Bool
}

struct VerifyOtpNewResponse: Codable {
    let data: VerifyOtpNewResponseData?
    let code: String
    let message: String?          // ⚠️ optional
    let localizedMessage: String? // ⚠️ optional
    let errors: [APIErrorDetail]?
    let currentTime: Int64        // ⚠️ Int64 cho số lớn
    let traceId: String
    let success: Bool
}

struct APIErrorDetail: Codable {
    let code: String
    let message: String?
    let localizedMessage: String?
    let field: String?
    let params: [String]?
}




extension VerifyOtpNewResponse {

    var displayMessage: String {

        // 1️⃣ Ưu tiên lỗi business từ errors[]
        if let firstError = errors?.first?.localizedMessage,
           !firstError.isEmpty {
            return firstError
        }

        // 4️⃣ Không có lỗi thật → TRẢ RỖNG
        return ""
    }
}
