//
//  ProfileRepository.swift
//  Eluxia
//
//  Created by admin on 31/5/26.
//

import Foundation



protocol ProfileRepository {

    func getProfile() async throws -> ProfileResponse
}



struct ProfileRepositoryImpl: ProfileRepository {

    func getProfile() async throws -> ProfileResponse {

        let resource =
        Resource<ProfileResponse>(

            path: "auth/user-portal/profile",

            method: .get,

            authorized: true
        )

        return try await APIService.shared.request(
            resource,
            useAuthen: true
        )
    }
}
