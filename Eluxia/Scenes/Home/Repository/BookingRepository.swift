//
//  BookingRepository.swift
//  Eluxia
//
//  Created by admin on 31/10/25.
//

import Foundation



protocol BookingRepository {
    func createBooking(payload: BookingCreateRequest) async throws -> BookingCreateData
    func confirmBooking(bookingId: String) async throws -> ConfirmBookingEnvelope
}

struct BookingRepositoryImpl: BookingRepository {
    func createBooking(payload: BookingCreateRequest) async throws -> BookingCreateData {
        let res = try await APIService.shared.request(
            Resource<BookingCreateResponse>(
                path: "flight/api/booking/create",
                method: .post,
                body: payload, authorized: true
            )
        )
        guard res.isSuccess, let data = res.data else {
            throw APIError.custom(res.message)
        }
        return data
    }
    
    public func confirmBooking(bookingId: String) async throws -> ConfirmBookingEnvelope {
           let path = "flight/api/booking/\(bookingId)/confirm-booking"
           
           let resource = Resource<ConfirmBookingEnvelope>(
               path: path,
               method: .get,
               body: nil,            // GET không có body
               authorized: true,
               headers: [:],
               queryItems: nil
           )
           
           return try await APIService.shared.request(resource)
       }
    
    
}
