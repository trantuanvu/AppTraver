//
//  ResetPasswordNewUseCase.swift
//  Eluxia
//
//  Created by admin on 24/12/25.
//

import Foundation

struct ResetPasswordNewUseCase {

    private let repository: AuthRepository

    init(repository: AuthRepository) {
        self.repository = repository
    }

    func execute(email: String, newPassword: String,confirmNewPassword: String) async throws -> ResetPasswordNewResponse {
        try await repository.resetPasswordNew(email: email, newPassword: newPassword,confirmNewPassword: confirmNewPassword )
    }
}
