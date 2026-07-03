

// PassengerInfoRepository.swift

import Foundation

public protocol PassengerInfoRepository {
    func createPassengerInfo(bookingId: String, body: PassengerInfoRequest) async throws -> PassengerInfoResponse
}


public struct PassengerInfoRepositoryImpl: PassengerInfoRepository {
    public init() {}

    public func createPassengerInfo(bookingId: String, body: PassengerInfoRequest) async throws -> PassengerInfoResponse {
        let resource = Resource<PassengerInfoResponse>(
            path: "flight/api/booking/\(bookingId)/passengerInformation",
            method: .post,
            body: body,
            authorized: true,
            headers: [:],
            queryItems: nil
        )

        // APIService chỉ throw khi lỗi network / HTTP, không quan tâm field "success"
        let response = try await APIService.shared.request(resource)
        return response
    }
}
