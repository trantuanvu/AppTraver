//
//  VerifyDeleteOtpUseCase.swift
//  KFly
//
//  Created by admin on 18/6/26.
//



import Foundation

final class VerifyDeleteOtpUseCase {

    private let repository: DeleteAccountRepository

    init(
        repository: DeleteAccountRepository =
        DeleteAccountRepositoryImpl()
    ) {
        self.repository = repository
    }

    func execute(
        otpCode: String
    )
    async throws -> DeleteAccountOtpResponse {

        try await repository.verifyDeleteOtp(
            otpCode: otpCode
        )
    }
}
