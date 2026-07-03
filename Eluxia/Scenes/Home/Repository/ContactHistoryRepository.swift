//
//  ContactHistoryRepository.swift
//  Eluxia
//
//  Created by admin on 23/3/26.
//

import Foundation

public protocol ContactHistoryRepository {
    func getContactHistory() async throws -> ContactHistoryResponse
}

public struct ContactHistoryRepositoryImpl: ContactHistoryRepository {
    public init() {}

    public func getContactHistory() async throws -> ContactHistoryResponse {
        let resource = Resource<ContactHistoryResponse>(
            path: "flight/api/booking/contacts/history",
            method: .get,
            body: nil,
            authorized: true
        )

        return try await APIService.shared.request(resource)
    }
}
