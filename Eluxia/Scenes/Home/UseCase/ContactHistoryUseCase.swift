//
//  ContactHistoryUseCase.swift
//  Eluxia
//
//  Created by admin on 23/3/26.
//

import Foundation

public struct ContactHistoryUseCase {
    private let repo: ContactHistoryRepository

    public init(repo: ContactHistoryRepository = ContactHistoryRepositoryImpl()) {
        self.repo = repo
    }

    public func execute() async throws -> ContactHistoryResponse {
        return try await repo.getContactHistory()
    }
}
