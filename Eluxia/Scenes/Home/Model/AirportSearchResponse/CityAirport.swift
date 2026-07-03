//
//  CityAirport.swift
//  Eluxia
//
//  Created by admin on 10/9/25.
//

import Foundation

//struct CityAirport: Identifiable,Equatable {
//    let id = UUID()
//    let code: String
//    let airportName: String
//    let city: String
//    let country: String
//}

struct CityAirport: Identifiable, Equatable {
    let id = UUID()
    let code: String
    let airportName: String
    let city: String?        // ✅ FIX
    let country: String?     // ✅ FIX
}


extension CityAirport {
    init(_ dto: AirportDTO) {
        self.init(
            code: dto.code,
            airportName: dto.name,
            city: dto.cityName,
            country: dto.countryName
        )
    }
}
