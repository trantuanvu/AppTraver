//
//  SubmitDeletionSurveyUseCase.swift
//  KFly
//
//  Created by admin on 18/6/26.
//


import Foundation

final class SubmitDeletionSurveyUseCase {

    private let repository:
    DeleteAccountRepository

    init(
        repository: DeleteAccountRepository =
        DeleteAccountRepositoryImpl()
    ) {
        self.repository = repository
    }

    func execute(
        request: DeleteSurveyRequest
    ) async throws -> DeleteSurveyResponse {

        try await repository.submitDeletionSurvey(
            request: request
        )
    }
}
