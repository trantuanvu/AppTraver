//
//  CancelMyBookingRepository.swift
//  Eluxia
//
//  Created by admin on 3/12/25.
//


import Foundation

protocol CancelMyBookingRepository {
    func cancel(bookingId: String) async throws -> CancelMyBookingEnvelopeDTO
    // NEW: submit request hủy
      func submitCancel(
          body: CancelMyBookingSubmitRequestDTO
      ) async throws -> CancelMyBookingSubmitEnvelopeDTO
}

struct CancelMyBookingRepositoryImpl: CancelMyBookingRepository {
    
    private let apiService: APIService

    init(apiService: APIService = .shared) {
        self.apiService = apiService
    }

    func cancel(bookingId: String) async throws -> CancelMyBookingEnvelopeDTO {
        let resource = Resource<CancelMyBookingEnvelopeDTO>(
            path: "flight/api/booking/my-booking/cancel/\(bookingId)",
            method: .get,
            authorized: true
        )

        return try await apiService.request(resource)
    }
    
    // PUT booking/my-booking/cancel
    func submitCancel(
        body: CancelMyBookingSubmitRequestDTO
    ) async throws -> CancelMyBookingSubmitEnvelopeDTO {

        let resource = Resource<CancelMyBookingSubmitEnvelopeDTO>(
            path: "flight/api/booking/my-booking/cancel",
            method: .put,          // ⬅️ chỉ .put
            body: body,            // ⬅️ truyền body qua tham số init
            authorized: true
        )

        return try await apiService.request(resource)
    }
}
