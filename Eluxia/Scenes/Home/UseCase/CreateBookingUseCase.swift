//
//  CreateBookingUseCase.swift
//  Eluxia
//
//  Created by admin on 31/10/25.
//


// CreateBookingUseCase.swift
import Foundation

struct CreateBookingUseCase {
    private let repo: BookingRepository
    init(repo: BookingRepository = BookingRepositoryImpl()) { self.repo = repo }
    func execute(_ payload: BookingCreateRequest) async throws -> BookingCreateData {
        try await repo.createBooking(payload: payload)
    }
}
