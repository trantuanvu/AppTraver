//
//  VerifyOtpNewUseCase.swift
//  Eluxia
//
//  Created by admin on 18/12/25.
//

import Foundation

struct VerifyOtpNewUseCase {
    private let repository: AuthRepository

    init(repository: AuthRepository = AuthRepositoryImpl()) {
        self.repository = repository
    }

    func execute(email: String, otpCode: String, otpCodeType: String) async throws -> VerifyOtpNewResponse {
        let request = VerifyOtpNewRequest(otpCode: otpCode, email: email, otpCodeType: otpCodeType)
        return try await repository.verifyOtpNew(request: request)
    }
}
