//
//  PutSupportBookingFeeUseCase.swift
//  Eluxia
//
//  Created by admin on 20/1/26.
//


// PutSupportBookingFeeUseCase.swift
import Foundation

public struct PutSupportBookingFeeUseCase {
    private let repo: BookingPricingRepository
    public init(repo: BookingPricingRepository = BookingPricingRepositoryImpl()) {
        self.repo = repo
    }

    public func execute(bookingId: String) async throws -> SupportBookingFeeEnvelope {
        try await repo.putSupportBookingFee(bookingId: bookingId)
    }
}
