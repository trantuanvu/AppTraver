//
//  AirportDTO.swift
//  Eluxia
//
//  Created by admin on 4/10/25.
//

import Foundation

//struct AirportDTO: Decodable {
//    let code: String
//    let name: String         // "Hendersonville Arpt."
//    let cityName: String     // "Hendersonville"
//    let countryName: String  // "United States"
//}

struct AirportDTO: Decodable, Identifiable {
    let code: String
    let cityName: String?        // ✅ đúng (API có null)
    let countryName: String?     // ✅ để optional cho an toàn
    let timeZone: String?        // ✅ API có null
    let name: String
    let source: String

    var id: String { code }
}



struct AirportSearchResponse: Decodable {
    let isSuccess: Bool
    let message: String?
    let data: [AirportDTO]?
}
