// MyBookingsRepository.swift

import Foundation

protocol MyBookingsRepository {
    func fetchMyBookings(filter: MyBookingsFilter) async throws -> MyBookingListEnvelopeDTO
}

struct MyBookingsRepositoryImpl: MyBookingsRepository {
    private let apiService: APIService

    // internal, dùng được default = .shared
    init(apiService: APIService = .shared) {
        self.apiService = apiService
    }

    func fetchMyBookings(filter: MyBookingsFilter) async throws -> MyBookingListEnvelopeDTO {
        let resource = Resource<MyBookingListEnvelopeDTO>(
            path: "flight/api/booking/my-booking",
            method: .get,
            body: nil,
            authorized: true,
            headers: [:],
            queryItems: filter.toQueryItems()
        )

        return try await apiService.request(resource)
    }
}

