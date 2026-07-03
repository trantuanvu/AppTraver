//
//  UserProfileRepository.swift
//  Eluxia
//
//  Created by admin on 24/3/26.
//

import Foundation

public protocol UserProfileRepository {
    func getUserProfile() async throws -> UserProfileResponse
}

public struct UserProfileRepositoryImpl: UserProfileRepository {

    public init() {}

    public func getUserProfile() async throws -> UserProfileResponse {

        let resource = Resource<UserProfileResponse>(
            path: "auth/user-portal/profile",
            method: .get,
            body: nil,
            authorized: true
        )

        return try await APIService.shared.request(resource)
    }
}
