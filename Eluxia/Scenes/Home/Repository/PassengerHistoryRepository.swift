//
//  PassengerHistoryRepository.swift
//  Eluxia
//
//  Created by admin on 24/3/26.
//

import Foundation



public protocol PassengerHistoryRepository {
    func getPassengerHistory() async throws -> PassengerHistoryResponse
}

public struct PassengerHistoryRepositoryImpl: PassengerHistoryRepository {
    public init() {}

    public func getPassengerHistory() async throws -> PassengerHistoryResponse {
        let resource = Resource<PassengerHistoryResponse>(
            path: "flight/api/booking/passengers/history", // ✅ đúng path bạn đưa
            method: .get,
            body: nil,
            authorized: true
        )

        return try await APIService.shared.request(resource)
    }
}
