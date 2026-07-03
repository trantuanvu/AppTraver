//
//  DisconnectAppleUseCase.swift
//  Eluxia
//
//  Created by admin on 1/6/26.
//


import Foundation

struct DisconnectAppleUseCase {

    private let repository:
    AppleDisconnectRepository

    init(
        repository:
        AppleDisconnectRepository =
        AppleDisconnectRepositoryImpl()
    ) {
        self.repository = repository
    }

    func execute() async throws {

        let response =
        try await repository.disconnectApple()

        if response.success == false {

            throw APIError.custom(
                response.displayMessage
            )
        }
    }
}
