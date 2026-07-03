//
//  PassengerHistoryUseCase.swift
//  Eluxia
//
//  Created by admin on 24/3/26.
//

import Foundation


public struct PassengerHistoryUseCase {
    private let repo: PassengerHistoryRepository

    public init(repo: PassengerHistoryRepository = PassengerHistoryRepositoryImpl()) {
        self.repo = repo
    }

    public func execute() async throws -> PassengerHistoryResponse {
        return try await repo.getPassengerHistory()
    }
}
