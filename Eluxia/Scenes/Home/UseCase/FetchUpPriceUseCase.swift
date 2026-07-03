//
//  FetchUpPriceUseCase.swift
//  Eluxia
//
//  Created by admin on 14/10/25.
//





import Foundation

struct FetchUpPriceUseCase {
    private let repo: UpPriceRepository

    init(repo: UpPriceRepository = UpPriceRepositoryImpl()) {
        self.repo = repo
    }

    /// Lấy toàn bộ item từ API (không chỉ lấy phần tử đầu tiên)
    func execute(
        flightId: String,
        searchId: String,
        itineraryType: ItineraryType
    ) async throws -> [UpPriceItemDTO] { // Giữ nguyên trả về mảng
        // Fetch dữ liệu từ repository
        let items = try await repo.fetchUpPrice(
            flightId: flightId,
            searchId: searchId,
            itineraryType: itineraryType
        )
        
        return items // Trả về toàn bộ mảng
    }
}
