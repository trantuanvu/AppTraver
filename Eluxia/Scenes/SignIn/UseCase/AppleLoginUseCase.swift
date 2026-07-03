//
//  AppleLoginUseCase.swift
//  Eluxia
//
//  Created by admin on 25/5/26.
//




import Foundation

struct AppleLoginUseCase {

    private let repository: AuthRepository

    init(repository: AuthRepository = AuthRepositoryImpl()) {
        self.repository = repository
    }

    func execute(
        request: AppleLoginRequest
    ) async throws -> AppleLoginResponse {

        let response =
        try await repository.loginWithApple(
            request: request
        )

        // backend fail
        if response.success == false {
            throw APIError.custom(
                response.displayMessage
            )
        }

        guard response.data != nil else {
            throw APIError.custom(
                "Invalid server response"
            )
        }

        return response
    }
}
