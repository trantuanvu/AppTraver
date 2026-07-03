


// RevalidateRepository.swift
import Foundation

protocol RevalidateRepository {
    func revalidate(bookingId: String) async throws -> RevalidateEnvelopeDTO
}

struct RevalidateRepositoryImpl: RevalidateRepository {
    func revalidate(bookingId: String) async throws -> RevalidateEnvelopeDTO {
        let resource = Resource<RevalidateEnvelopeDTO>(
            path: "flight/api/booking/\(bookingId)/revalidate",
            method: .post,
            body: EmptyBody(),     // nếu APIService cho phép nil, có thể truyền nil
            authorized: true,
            headers: [:],
            queryItems: nil
        )
        return try await APIService.shared.request(resource)
    }
}

struct EmptyBody: Encodable {}
