//
//  ConfirmBookingUseCase.swift
//  Eluxia
//
//  Created by admin on 14/11/25.
//

//

import Foundation

struct ConfirmBookingUseCase {
    private let repo: BookingRepository

    init(repo: BookingRepository = BookingRepositoryImpl()) {
        self.repo = repo
    }
    
    func execute(bookingId: String) async throws -> ConfirmBookingEnvelope {
        try await repo.confirmBooking(bookingId: bookingId)
    }
}
