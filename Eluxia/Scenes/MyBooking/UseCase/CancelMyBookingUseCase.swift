//
//  CancelMyBookingUseCase.swift
//  Eluxia
//
//  Created by admin on 3/12/25.
//


// CancelMyBookingUseCase.swift
// Eluxia

import Foundation

// CancelMyBookingUseCase.swift



protocol CancelMyBookingUseCaseType {
    // load thông tin hủy
    func execute(bookingId: String) async throws -> CancelMyBookingEnvelopeDTO

    // NEW: submit yêu cầu hủy
    func submitCancellation(
        _ body: CancelMyBookingSubmitRequestDTO
    ) async throws -> CancelMyBookingSubmitEnvelopeDTO
}


struct CancelMyBookingUseCase: CancelMyBookingUseCaseType {

    private let repo: CancelMyBookingRepository

    init(repo: CancelMyBookingRepository = CancelMyBookingRepositoryImpl()) {
        self.repo = repo
    }

    func execute(bookingId: String) async throws -> CancelMyBookingEnvelopeDTO {
        try await repo.cancel(bookingId: bookingId)
    }
    
    func submitCancellation(
          _ body: CancelMyBookingSubmitRequestDTO
      ) async throws -> CancelMyBookingSubmitEnvelopeDTO {
          try await repo.submitCancel(body: body)
      }
}
