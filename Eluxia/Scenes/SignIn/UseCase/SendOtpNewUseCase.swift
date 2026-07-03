//
//  SendOtpNewUseCase.swift
//  Eluxia
//
//  Created by admin on 18/12/25.
//

import Foundation

class SendOtpNewUseCase {
    private let repository: AuthOtpRepository

    init(repository: AuthOtpRepository = AuthOtpRepository()) {
        self.repository = repository
    }

    func execute(email: String, otpCodeType: OtpCodeType) async throws -> SendOtpResponse {
        try await repository.sendOtp(email: email,otpCodeType: otpCodeType)
    }
}
