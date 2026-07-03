//
//  CancelPaymentUseCase.swift
//  KFly
//
//  Created by admin on 11/6/26.
//


import Foundation

public struct CancelPaymentUseCase {

    private let repo: PaymentRepository

    public init(
        repo: PaymentRepository = PaymentRepositoryImpl()
    ) {
        self.repo = repo
    }

    public func execute(
        paymentId: String
    ) async throws -> CancelPaymentEnvelope {

        try await repo.cancelPayment(
            paymentId: paymentId
        )
    }
}
