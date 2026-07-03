//
//  GoogleLoginUseCase.swift
//  Eluxia
//
//  Created by admin on 20/12/25.
//



// GoogleLoginUseCase.swift
import Foundation

struct GoogleLoginUseCase {
    
    private let repository: AuthRepository
    
    init(repository: AuthRepository = AuthRepositoryImpl()) {
        self.repository = repository
    }
    
    func execute(accessToken: String, idToken: String) async throws -> GoogleLoginResponse {
        let request = GoogleLoginRequest(accessToken: accessToken, idToken: idToken)
        let response = try await repository.loginWithGoogle(request: request)
        
        // 1️⃣ Backend báo lỗi (success = false)
        if response.success == false {
            throw APIError.custom(response.displayMessage)
        }
        
        // 2️⃣ Thành công nhưng thiếu data
        guard let data = response.data else {
            throw APIError.custom("Invalid server response.")
        }
        
        // 3️⃣ OK
        return response
    }
}
