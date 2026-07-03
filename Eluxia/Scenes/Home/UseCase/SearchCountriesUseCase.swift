//
//  SearchCountriesUseCase.swift
//  Eluxia
//
//  Created by admin on 29/10/25.
//
// Domain/UseCases/SearchCountriesUseCase.swift

// Domain/UseCases/SearchCountriesUseCase.swift
import Foundation

struct SearchCountriesUseCase {
    private let repo: CountryRepository

    init(repo: CountryRepository = CountryRepositoryImpl()) {
        self.repo = repo
    }

    func execute(searchKey: String) async throws -> [Country] {
        let dtos = try await repo.searchCountries(searchKey: searchKey)
        return dtos.map(CountryMapper.map(_:))
    }
}
