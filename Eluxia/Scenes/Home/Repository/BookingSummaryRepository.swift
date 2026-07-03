//
//  BookingSummaryRepository.swift
//  Eluxia
//
//  Created by admin on 1/12/25.
//

//

import Foundation

public protocol BookingSummaryRepository {
    func getBookingSummary(bookingId: String) async throws -> BookingSummaryEnvelope
}

public struct BookingSummaryRepositoryImpl: BookingSummaryRepository {
    public init() {}

    public func getBookingSummary(bookingId: String) async throws -> BookingSummaryEnvelope {
        let resource = Resource<BookingSummaryEnvelope>(
            path: "flight/api/booking/\(bookingId)/summary",
            method: .get,
            body: nil as EmptyBody?,      // GET, không có body
            authorized: true,
            headers: [:],
            queryItems: nil
        )
        return try await APIService.shared.request(resource)
    }
}
