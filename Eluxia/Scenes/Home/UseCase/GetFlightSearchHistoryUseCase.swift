//
//  GetFlightSearchHistoryUseCase.swift
//  Eluxia
//
//  Created by admin on 4/10/25.
//

import Foundation


struct GetFlightSearchHistoryUseCase {
    private let repo: FlightSearchHistoryRepository
    init(repo: FlightSearchHistoryRepository = FlightSearchHistoryRepositoryImpl()) {
        self.repo = repo
    }

    /// Trả về [RecentSearch] đã map sẵn cho UI, có thể giới hạn số lượng (mặc định 3)
    func execute(limit: Int = 3) async throws -> [RecentSearch] {
        let res = try await repo.getHistory()
        guard res.isSuccess else { throw APIError.custom(res.message) }
        let mapped = (res.data ?? []).map(RecentSearch.init)
        return Array(mapped.prefix(limit))
    }
}
