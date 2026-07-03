//
//  DeleteAccountUseCase.swift
//  KFly
//
//  Created by admin on 18/6/26.
//



import Foundation

final class DeleteAccountUseCase {

    private let repository:
    DeleteAccountRepository

    init(
        repository: DeleteAccountRepository =
        DeleteAccountRepositoryImpl()
    ) {
        self.repository = repository
    }

    func execute()
    async throws -> DeleteAccountResponse {

        try await repository.deleteAccount()
    }
}
