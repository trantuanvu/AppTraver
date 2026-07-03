//
//  SearchReturnFlightRequest.swift
//  Eluxia
//
//  Created by admin on 9/10/25.
//


import Foundation

// SearchReturnFlightRequest.swift
struct SearchReturnFlightRequest: Encodable {
    let searchId: String
    let flightId: String
    let returnDate: String?   // ✅ optional

    enum CodingKeys: String, CodingKey { case searchId, flightId, returnDate }

    func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encode(searchId, forKey: .searchId)
        try c.encode(flightId, forKey: .flightId)
        try c.encodeIfPresent(returnDate, forKey: .returnDate)   // ✅ chỉ gửi khi có
    }
}
