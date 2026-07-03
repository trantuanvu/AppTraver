//
//  BookingPricingRepository.swift
//  Eluxia
//
//  Created by admin on 8/11/25.
//


// ✅ NEW: Repository interface + impl for priceDetails
import Foundation

public protocol BookingPricingRepository {
    func postCalculateFee(bookingId: String, body: PriceDetailsRequest) async throws -> PriceDetailsEnvelope
    func postPriceDetails(bookingId: String, body: PriceDetailsRequest) async throws -> PriceDetailsEnvelope
    // ✅ NEW
       func postRecalculateFee(bookingId: String) async throws -> PriceDetailsEnvelope
    // ✅ NEW
       func putSupportBookingFee(bookingId: String) async throws -> SupportBookingFeeEnvelope
}



public struct BookingPricingRepositoryImpl: BookingPricingRepository {
    public init() {}
    //  path: "booking/\(bookingId)/priceDetails",
    public func postPriceDetails(bookingId: String, body: PriceDetailsRequest) async throws -> PriceDetailsEnvelope {
        let resource = Resource<PriceDetailsEnvelope>(
            path: "flight/api/booking/\(bookingId)/calculateFee",
            method: .post,
            body: body,
            authorized: true,
            headers: [:],
            queryItems: nil
        )
        return try await APIService.shared.request(resource)
    }
    
    public func postCalculateFee(bookingId: String, body: PriceDetailsRequest) async throws -> PriceDetailsEnvelope {
        let resource = Resource<PriceDetailsEnvelope>(
            path: "flight/api/booking/\(bookingId)/priceDetails",
            method: .post,
            body: body,
            authorized: true
        )
        return try await APIService.shared.request(resource)
    }

    
    // ✅ NEW: booking/{bookingId}/recalculateFee
       public func postRecalculateFee(bookingId: String) async throws -> PriceDetailsEnvelope {
           let resource = Resource<PriceDetailsEnvelope>(
               path: "flight/api/booking/\(bookingId)/recalculateFee",
               method: .post,
               body: EmptyBody(),          // POST không tham số
               authorized: true,
               headers: [:],
               queryItems: nil
           )
           return try await APIService.shared.request(resource)
       }
    
    // BookingPricingRepositoryImpl.swift
    public func putSupportBookingFee(bookingId: String) async throws -> SupportBookingFeeEnvelope {
        let resource = Resource<SupportBookingFeeEnvelope>(
            path: "flight/api/booking/\(bookingId)/backToEdit",
            method: .put,
            body: EmptyBody(),
            authorized: true
        )
        return try await APIService.shared.request(resource)
    }

    
}
