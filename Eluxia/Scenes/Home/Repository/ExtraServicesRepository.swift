


// ExtraServicesRepository.swift
import Foundation

protocol ExtraServicesRepository {
    func fetchExtraServices(bookingId: String, type: String) async throws -> [ExtraService]
    func fetchExtraEnvelope(bookingId: String, type: String) async throws -> ExtraServicesEnvelope
}

struct ExtraServicesRepositoryImpl: ExtraServicesRepository {
    
    func fetchExtraEnvelope(bookingId: String, type: String) async throws -> ExtraServicesEnvelope {
           let resource = Resource<ExtraServicesEnvelope>(
               path: "flight/api/booking/\(bookingId)/extraServices?type=\(type)",
               method: .get,
               body: nil,
               authorized: true,
               headers: [:],
               queryItems: nil
           )
           return try await APIService.shared.request(resource)
       }
    
    func fetchExtraServices(bookingId: String, type: String) async throws -> [ExtraService] {
        let resource = Resource<ExtraServicesEnvelope>(
            path: "flight/api/booking/\(bookingId)/extraServices?type=\(type)",
            method: .get,
            body: nil,
            authorized: true,
            headers: [:],
            queryItems: nil
        )

        let envelope = try await APIService.shared.request(resource)
        // DÙ data[bookingId] không tồn tại (backend đổi key), Mapper vẫn fallback mảng đầu tiên
        let services = ExtraServicesMapper.map(
            envelope: envelope,
            preferBookingId: bookingId,
            desiredType: type
        )
        guard !services.isEmpty else {
           // throw APIError.custom("No valid extra services for \(type).")
            throw APIError.custom("Extra baggage isn't suported for this flight \(type).")
        }
        return services
    }
}
