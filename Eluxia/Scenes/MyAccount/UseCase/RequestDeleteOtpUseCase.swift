//
//  RequestDeleteOtpUseCase.swift
//  KFly
//
//  Created by admin on 15/6/26.
//


import Foundation

final class RequestDeleteOtpUseCase {

    private let repository: DeleteAccountRepository

    init(
        repository: DeleteAccountRepository =
        DeleteAccountRepositoryImpl()
    ) {
        self.repository = repository
    }

    func execute()
    async throws -> DeleteAccountOtpResponse {

        try await repository.requestDeleteOtp()
    }
}
