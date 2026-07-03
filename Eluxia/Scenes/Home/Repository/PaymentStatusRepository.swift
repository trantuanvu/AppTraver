//
//  PaymentStatusRepository.swift
//  Eluxia
//
//  Created by admin on 12/11/25.
//


// PaymentStatusRepository.swift
// PaymentStatusRepository.swift
import Foundation

 protocol PaymentStatusRepository {
    func fetchPaymentStatus(paymentId: String) async throws -> PaymentStatusResponse
}

 struct PaymentStatusRepositoryImpl: PaymentStatusRepository {
    public init() {}

    public func fetchPaymentStatus(paymentId: String) async throws -> PaymentStatusResponse {
        let resource = Resource<PaymentStatusResponse>(
            path: "flight/api/payment/\(paymentId)/status", // Replace with the actual endpoint
            method: .get,
            body: nil,
            authorized: true,
            headers: [:],
            queryItems: nil
        )
        return try await APIService.shared.request(resource)
    }
}

