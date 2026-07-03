//
//  PostPriceDetailsUseCase.swift
//  Eluxia
//
//  Created by admin on 8/11/25.
//



// ✅ NEW: UseCase wrapper
import Foundation

public struct PostPriceDetailsUseCase {
    private let repo: BookingPricingRepository
    public init(repo: BookingPricingRepository = BookingPricingRepositoryImpl()) {
        self.repo = repo
    }
    public func execute(bookingId: String, request: PriceDetailsRequest) async throws -> PriceDetailsEnvelope {
        try await repo.postPriceDetails(bookingId: bookingId, body: request)
    }
}


public struct PostCalculateFeeUseCase {
    private let repo: BookingPricingRepository
    public init(repo: BookingPricingRepository = BookingPricingRepositoryImpl()) { self.repo = repo }

    public func execute(bookingId: String, request: PriceDetailsRequest) async throws -> PriceDetailsEnvelope {
        try await repo.postCalculateFee(bookingId: bookingId, body: request)
    }
}
