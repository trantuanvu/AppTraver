//
//  CheckoutPaymentUseCase.swift
//  Eluxia
//
//  Created by admin on 12/11/25.
//

// CheckoutPaymentUseCase.swift
import Foundation

public struct CheckoutPaymentUseCase {
    private let repo: PaymentRepository
    public init(repo: PaymentRepository = PaymentRepositoryImpl()) { self.repo = repo }

    func execute(bookingId: String,
                        gateway: PaymentGateway,
                        orderType: String = "Flight") async throws -> PaymentCheckoutEnvelope {
        let req = PaymentCheckoutRequest(gateway: gateway.rawValue, orderType: orderType, orderKey: bookingId)
        return try await repo.checkout(body: req)
    }
}
