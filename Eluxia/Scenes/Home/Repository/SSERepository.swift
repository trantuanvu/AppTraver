//
//  SSERepository.swift
//  Eluxia
//
//  Created by admin on 9/12/25.
//

import Foundation

protocol SSERepository {
    func subscribeToPaymentStatus(paymentId: String) async throws -> SSESubscribeResponse
}

class SSERepositoryImpl: SSERepository {
    func subscribeToPaymentStatus(paymentId: String) async throws -> SSESubscribeResponse {
        let resource = Resource<SSESubscribeResponse>(
            path: "flight/api/sse/subscribe/payment/\(paymentId)",  // Dynamic path với paymentId
            method: .get,
            authorized: true
        )
        
        return try await APIService.shared.request(resource)
    }
}
