


// Network/Repositories/CountryRepository.swift
import Foundation

protocol CountryRepository {
    func searchCountries(searchKey: String) async throws -> [CountryDTO]
}

struct CountryRepositoryImpl: CountryRepository {
    func searchCountries(searchKey: String) async throws -> [CountryDTO] {
        let q = normalizeLite(searchKey)
        let resource = Resource<CountrySearchResponse>(
            path: "flight/api/metadata/country",
            method: .get,
            authorized: true,
            queryItems: [URLQueryItem(name: "searchKey", value: q)]
        )

        let res = try await APIService.shared.request(resource)
        guard res.success else {
            throw APIError.custom(res.message ?? "Search country failed")
        }
        return res.data
    }

    private func normalizeLite(_ raw: String) -> String {
        var s = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        s = s.replacingOccurrences(of: "\\s+", with: " ", options: .regularExpression)
        return s
    }
}
