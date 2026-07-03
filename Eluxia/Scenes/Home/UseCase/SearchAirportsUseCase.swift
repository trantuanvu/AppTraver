//
//  SearchAirportsUseCase.swift
//  Eluxia
//
//  Created by admin on 4/10/25.
//

import Foundation



struct SearchAirportsUseCase {
    private let repo: AirportRepository

    init(repo: AirportRepository = AirportRepositoryImpl()) {
        self.repo = repo
    }

//    func execute(searchKey: String) async throws -> [CityAirport] {
//        let dtos = try await repo.searchAirports(searchKey: searchKey)
//        // Map sang CityAirport bạn đang dùng trong UI
//        return dtos.map {
//            CityAirport(code: $0.code,
//                        airportName: $0.name,
//                        city: $0.cityName,
//                        country: $0.countryName)
//        }
//    }
    
    func execute(searchKey: String) async throws -> [CityAirport] {
        let dtos = try await repo.searchAirports(searchKey: searchKey)
        return dtos.map(CityAirport.init)
    }

}
