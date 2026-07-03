//
//  SSESubscribeUseCase.swift
//  Eluxia
//
//  Created by admin on 9/12/25.
//

import Foundation

class SSESubscribeUseCase {
    private let repository: SSERepository
    
    init(repository: SSERepository = SSERepositoryImpl()) {
        self.repository = repository
    }
    
    // Thực hiện gọi API subscribe SSE với paymentId
    func execute(paymentId: String) async throws -> SSESubscribeResponse {
        return try await repository.subscribeToPaymentStatus(paymentId: paymentId)
    }
}


