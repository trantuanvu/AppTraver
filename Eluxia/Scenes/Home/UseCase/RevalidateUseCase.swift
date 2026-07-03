//
//  RevalidateUseCase.swift
//  Eluxia
//
//  Created by admin on 4/11/25.
//


// RevalidateUseCase.swift
import Foundation

struct RevalidateUseCase {
    private let repo: RevalidateRepository
    init(repo: RevalidateRepository = RevalidateRepositoryImpl()) {
        self.repo = repo
    }

    func execute(bookingId: String) async throws -> RevalidateEnvelopeDTO {
        try await repo.revalidate(bookingId: bookingId)
    }
}
