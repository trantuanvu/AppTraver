//
//  AuthOtpRepository.swift
//  Eluxia
//
//  Created by admin on 18/12/25.
//

import Foundation

class AuthOtpRepository {
    private let apiService: APIService

    init(apiService: APIService = .shared) {
        self.apiService = apiService
    }

    func sendOtp(email: String, otpCodeType: OtpCodeType) async throws -> SendOtpResponse {
        let body: [String: String] = [
            "email": email,
            "otpCodeType": otpCodeType.rawValue
        ]

        let resource = Resource<SendOtpResponse>(
            path: "auth/devices/otp/request",
            method: .post,
            body: body,          // ✅ truyền Dictionary Encodable trực tiếp
            authorized: true
        )

        return try await apiService.request(resource, useAuthen: true)
    }
}

