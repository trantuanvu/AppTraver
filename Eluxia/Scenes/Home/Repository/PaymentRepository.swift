// PaymentRepository.swift
import Foundation

public protocol PaymentRepository {
    func checkout(body: PaymentCheckoutRequest) async throws -> PaymentCheckoutEnvelope
    func cancelPayment(paymentId: String) async throws -> CancelPaymentEnvelope
    func syncPayment(paymentId: String) async throws -> SyncPaymentEnvelope
}

public struct PaymentRepositoryImpl: PaymentRepository {
    public init() {}

    public func checkout(body: PaymentCheckoutRequest) async throws -> PaymentCheckoutEnvelope {
        let resource = Resource<PaymentCheckoutEnvelope>(
            path: "flight/api/payment/checkout",
            method: .post,
            body: body,
            authorized: true,
            headers: [:],
            queryItems: nil
        )
        return try await APIService.shared.request(resource)
    }
    
    public func cancelPayment(paymentId: String) async throws -> CancelPaymentEnvelope {

        let resource = Resource<CancelPaymentEnvelope>(
            path: "flight/payment/\(paymentId)/cancel",
            method: .delete,
            body: nil,
            authorized: true,
            headers: [:],
            queryItems: nil
        )

        return try await APIService.shared.request(resource)
    }
    
    public func syncPayment(paymentId: String) async throws -> SyncPaymentEnvelope {

        let resource = Resource<SyncPaymentEnvelope>(
            path: "flight/payment/\(paymentId)/sync",
            method: .post,
            body: Optional<String>.none,
            authorized: true,
            headers: [:],
            queryItems: nil
        )

        return try await APIService.shared.request(resource)
    }
    
}

