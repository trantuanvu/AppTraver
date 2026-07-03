//
//  CountryDTO.swift
//  Eluxia
//
//  Created by admin on 29/10/25.
//

// Network/DTOs/CountryDTO.swift

import Foundation

struct CountryDTO: Decodable {
    let code: String
    let name: String
    let flag: String?
    let dialCode: String?
}

struct CountrySearchResponse: Decodable {
    let success: Bool
    let data: [CountryDTO]
    let message: String?
    let currentTime: Int64?
    let traceId: String?
}
