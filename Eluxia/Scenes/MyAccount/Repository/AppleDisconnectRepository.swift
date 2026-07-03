//
//  AppleDisconnectRepository.swift
//  Eluxia
//
//  Created by admin on 1/6/26.
//



import Foundation

protocol AppleDisconnectRepository {

    func disconnectApple() async throws
    -> AppleDisconnectResponse
}

struct AppleDisconnectRepositoryImpl:
AppleDisconnectRepository {

    func disconnectApple() async throws
    -> AppleDisconnectResponse {

        let resource =
        Resource<AppleDisconnectResponse>(

            path: "auth/user-portal/profile/apple",

            method: .delete,

            authorized: true
        )

        return try await APIService.shared.request(
            resource,
            useAuthen: true
        )
    }
}
