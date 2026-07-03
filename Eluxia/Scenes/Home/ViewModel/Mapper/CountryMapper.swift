//
//  CountryMapper.swift
//  Eluxia
//
//  Created by admin on 29/10/25.
//

// Network/Mappers/CountryMapper.swift

import Foundation

struct Country {
    let code: String
    let name: String
    let flag: String?
    let dialCode: String?
}

enum CountryMapper {
    static func map(_ dto: CountryDTO) -> Country {
        Country(code: dto.code, name: dto.name, flag: dto.flag, dialCode: dto.dialCode)

    }

    static func toAreaCode(_ country: Country) -> AreaCode? {
           guard let dial = country.dialCode, !dial.isEmpty else { return nil }
           return AreaCode(
            code: dial, country: country.name,
               flag: country.flag ?? "flag",
               alpha2: country.code              // ⬅️ mang alpha-2 vào AreaCode
           )
    }
}

