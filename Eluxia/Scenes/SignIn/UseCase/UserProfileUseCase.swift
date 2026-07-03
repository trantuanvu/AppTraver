//
//  UserProfileUseCase.swift
//  Eluxia
//
//  Created by admin on 24/3/26.
//

import Foundation

public struct UserProfileUseCase {

    private let repo: UserProfileRepository

    public init(repo: UserProfileRepository = UserProfileRepositoryImpl()) {
        self.repo = repo
    }

    public func execute() async throws -> UserProfileResponse {
        return try await repo.getUserProfile()
    }
}
