//
//  GetBookingSummaryUseCase.swift
//  Eluxia
//
//  Created by admin on 1/12/25.
//


import Foundation

public struct GetBookingSummaryUseCase {
    private let repo: BookingSummaryRepository

    public init(repo: BookingSummaryRepository = BookingSummaryRepositoryImpl()) {
        self.repo = repo
    }

    public func execute(bookingId: String) async throws -> BookingSummaryEnvelope {
        try await repo.getBookingSummary(bookingId: bookingId)
    }
}
