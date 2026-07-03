

//  CheckFeeChangedUseCase.swift
//  Eluxia
//
//  Created by admin on 26/11/25.
//

import Foundation

public struct CheckFeeChangedUseCase {
    private let repo: CheckFeeChangedRepository

    public init(repo: CheckFeeChangedRepository = CheckFeeChangedRepositoryImpl()) {
        self.repo = repo
    }

    public func execute(bookingId: String,
                        body: PriceDetailsRequest
    ) async throws -> CheckFeeChangedResponse {
        try await repo.checkFeeChanged(bookingId: bookingId,body: body)
    }
}


