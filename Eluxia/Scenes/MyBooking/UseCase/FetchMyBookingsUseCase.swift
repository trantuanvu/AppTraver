//
//  FetchMyBookingsUseCase.swift
//  Eluxia
//
//  Created by admin on 27/11/25.
//


// FetchMyBookingsUseCase.swift

import Foundation

protocol FetchMyBookingsUseCaseType {
    func execute(filter: MyBookingsFilter) async throws -> MyBookingListEnvelopeDTO
}

struct FetchMyBookingsUseCase: FetchMyBookingsUseCaseType {
    private let repository: MyBookingsRepository

    init(repository: MyBookingsRepository = MyBookingsRepositoryImpl()) {
        self.repository = repository
    }

    func execute(filter: MyBookingsFilter) async throws -> MyBookingListEnvelopeDTO {
        try await repository.fetchMyBookings(filter: filter)
    }
}
