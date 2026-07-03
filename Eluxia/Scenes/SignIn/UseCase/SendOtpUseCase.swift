//
//  SendOtpUseCaseImpl.swift
//  Eluxia
//
//  Created by admin on 19/8/25.
//

import Foundation

struct SendOtpUseCase {
    private let repository: AuthRepository
    
    init(repository: AuthRepository) {
        self.repository = repository
    }
    
    func execute(email: String, otpCodeType: String,emailType:String) async throws -> SendOtpResponse {
        try await repository.sendOtp(email: email, otpCodeType: otpCodeType,emailType: emailType)
    }
}

