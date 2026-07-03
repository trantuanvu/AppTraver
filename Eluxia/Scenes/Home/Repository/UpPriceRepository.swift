



//  UpPriceRepository.swift
//  Eluxia
//
//  Created by admin on 14/10/25.
//

import Foundation

protocol UpPriceRepository {
    func fetchUpPrice(
        flightId: String,
        searchId: String,
        itineraryType: ItineraryType
    ) async throws -> [UpPriceItemDTO]
}

struct UpPriceRepositoryImpl: UpPriceRepository {
    
    /// DTO wrapper dùng riêng cho repo này:
    /// - Decode được cả kiểu success (isSuccess + data)
    /// - Và kiểu error chung (code + localizedMessage + success)
    private struct UpPriceResponseWrapperDTO: Decodable {
        let isSuccess: Bool?              // case success của UpPrice
        let message: String?
        let data: [UpPriceItemDTO]?       // data vé

        // phần error chung
        let code: String?
        let localizedMessage: String?
        let success: Bool?                // field `success` trong error JSON
        let traceId: String?
        let currentTime: Int64?
    }
    
    func fetchUpPrice(
        flightId: String,
        searchId: String,
        itineraryType: ItineraryType
    ) async throws -> [UpPriceItemDTO] {

        let qFlightId = flightId.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? flightId
        let qSearchId = searchId.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? searchId
        let qItin     = itineraryType.rawValue

        // ⚠️ CHỈ đổi generic từ UpPriceResponseDTO → UpPriceResponseWrapperDTO
        let resource = Resource<UpPriceResponseWrapperDTO>(
            path: "flight/api/flight/up-price?flightId=\(qFlightId)&searchId=\(qSearchId)&itineraryType=\(qItin)",
            method: .get,
            authorized: true
        )

        let res = try await APIService.shared.request(resource)

        // 1) ƯU TIÊN success case
        //    – Backend cũ: dùng isSuccess == true
        //    – Backend mới (nếu có) có thể trả success == true
        if res.isSuccess == true || res.success == true {
            return res.data ?? []
        }

        // 2) Nếu không success → map sang UpPriceAPIError để ViewModel xử lý
        let code = res.code ?? "UNKNOWN_ERROR"
        let msg  = res.message ?? "Unknown error"
        let loc  = res.localizedMessage ?? res.message ?? "Unknown error"

        throw UpPriceAPIError(
            code: code,
            message: msg,
            localizedMessage: loc
        )
    }
}
