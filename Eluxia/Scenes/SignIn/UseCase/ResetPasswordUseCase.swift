//
//  ResetPasswordUseCase.swift
//  Eluxia
//
//  Created by admin on 25/8/25.
//

import Foundation

struct ResetPasswordUseCase {
    
    private let repository: AuthRepository
    
    init(repository: AuthRepository) {
        self.repository = repository
    }
    
    func execute(email:String,oldPassword:String,newPassword:String,confirmNewPassword:String) async throws -> SendOtpResponse {
        try await repository.resetPassword(email: email, oldPassword: oldPassword, newPassword: newPassword, confirmNewPassword: confirmNewPassword)
    }
    
    
}
