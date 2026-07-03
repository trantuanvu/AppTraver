//
//  SignInWithPasswordUseCase.swift
//  Eluxia
//
//  Created by admin on 25/8/25.
//

import Foundation

struct SignInWithPasswordUseCase{
    
    private let repository: AuthRepository
    
    init(repository: AuthRepository = AuthRepositoryImpl()) {
           self.repository = repository
       }
    
    
    func execute(email: String, password: String) async throws -> SignInWithPasswordResponse {
           return try await repository.signInWithPassword(email: email, password: password)
       }
}
