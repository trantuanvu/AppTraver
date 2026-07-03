//
//  PassengerInfoUseCase.swift
//  Eluxia
//
//  Created by admin on 10/11/25.
//

// PassengerInfoUseCase.swift

import Foundation

public struct PassengerInfoUseCase {
    private let repo: PassengerInfoRepository

    public init(repo: PassengerInfoRepository = PassengerInfoRepositoryImpl()) {
        self.repo = repo
    }

    public func execute(bookingId: String, request: PassengerInfoRequest) async throws -> PassengerInfoResponse {
        // Gọi repository để gửi request và nhận phản hồi
        let response = try await repo.createPassengerInfo(bookingId: bookingId, body: request)
        

        return response
    }
}

