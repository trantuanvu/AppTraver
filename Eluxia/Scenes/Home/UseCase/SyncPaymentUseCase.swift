//
//  SyncPaymentUseCase.swift
//  KFly
//
//  Created by admin on 29/6/26.
//

import Foundation

public struct SyncPaymentUseCase {

    private let repo: PaymentRepository

    public init(
        repo: PaymentRepository = PaymentRepositoryImpl()
    ) {
        self.repo = repo
    }

    public func execute(
        paymentId: String
    ) async throws -> SyncPaymentEnvelope {

        try await repo.syncPayment(
            paymentId: paymentId
        )
    }
}
