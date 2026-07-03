//
//  SignInWithOtpUseCase.swift
//  Eluxia
//
//  Created by admin on 21/8/25.
//

import Foundation

struct SignInWithOtpUseCase {
    private let repository: AuthRepository
    
    init(repository: AuthRepository) {
        self.repository = repository
    }
    
    func execute(email: String, otpCode: String) async throws -> SignInResponse {
        try await repository.signInWithOtp(email: email, otpCode: otpCode)
    }
    
    
}
