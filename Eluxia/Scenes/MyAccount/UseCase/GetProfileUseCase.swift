//
//  GetProfileUseCase.swift
//  Eluxia
//
//  Created by admin on 31/5/26.
//

import Foundation


struct GetProfileUseCase {

    private let repository: ProfileRepository

    init(
        repository: ProfileRepository = ProfileRepositoryImpl()
    ) {
        self.repository = repository
    }

    func execute() async throws -> ProfileResponse {

        let response =
        try await repository.getProfile()

        if response.success == false {

            throw APIError.custom(
                response.displayMessage
            )
        }

        guard response.data != nil else {

            throw APIError.custom(
                "Profile data not found"
            )
        }

        return response
    }
}
