//
//  FetchExtraServicesUseCase.swift
//  Eluxia
//
//  Created by admin on 1/11/25.
//

import Foundation

struct FetchExtraServicesUseCase {
    private let repository: ExtraServicesRepository
    
    init(repository: ExtraServicesRepository = ExtraServicesRepositoryImpl()) {
        self.repository = repository
    }

    func execute(bookingId: String, type: String) async throws -> [ExtraService] {
        try await repository.fetchExtraServices(bookingId: bookingId, type: type)
    }
    /// Mới: lấy nguyên envelope để đọc `nameNumber` / header
       func fetchExtraEnvelope(bookingId: String, type: String) async throws -> ExtraServicesEnvelope {
           try await repository.fetchExtraEnvelope(bookingId: bookingId, type: type)
       }
}

