//
//  GetDeletionReasonsUseCase.swift
//  KFly
//
//  Created by admin on 18/6/26.
//


import Foundation

final class GetDeletionReasonsUseCase {

    private let repository: DeleteAccountRepository

    init(
        repository: DeleteAccountRepository =
        DeleteAccountRepositoryImpl()
    ) {
        self.repository = repository
    }

    func execute()
    async throws -> DeleteAccountReasonsResponse {

        try await repository.getDeletionReasons()
    }
}
