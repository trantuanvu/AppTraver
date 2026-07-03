//
//  CheckFeeChangedRepository.swift
//  Eluxia
//
//  Created by admin on 26/11/25.
//

//

import Foundation

public protocol CheckFeeChangedRepository {
    func checkFeeChanged(bookingId: String,
                         body: PriceDetailsRequest
    ) async throws -> CheckFeeChangedResponse
}

public struct CheckFeeChangedRepositoryImpl: CheckFeeChangedRepository {
    public init() {}

    public func checkFeeChanged(bookingId: String,body: PriceDetailsRequest) async throws -> CheckFeeChangedResponse {
        let resource = Resource<CheckFeeChangedResponse>(
            path: "flight/api/booking/\(bookingId)/checkFeeChanged",
            method: .post,
            body: body,   // hoặc `nil` nếu generic cho phép
            authorized: true,
            headers: [:],
            queryItems: nil
        )

        // APIService throw khi lỗi network / HTTP
        let response = try await APIService.shared.request(resource)
        return response
    }
}

