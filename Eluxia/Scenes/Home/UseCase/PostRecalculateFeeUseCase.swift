//
//  PostRecalculateFeeUseCase.swift
//  Eluxia
//
//  Created by admin on 12/11/25.
//

// PostRecalculateFeeUseCase.swift

import Foundation

public struct PostRecalculateFeeUseCase {
    private let repo: BookingPricingRepository
    public init(repo: BookingPricingRepository = BookingPricingRepositoryImpl()) {
        self.repo = repo
    }
    public func execute(bookingId: String) async throws -> PriceDetailsEnvelope {
        try await repo.postRecalculateFee(bookingId: bookingId)
    }
}

