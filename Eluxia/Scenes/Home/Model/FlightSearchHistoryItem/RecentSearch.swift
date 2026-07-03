//
//  RecentSearch.swift
//  Eluxia
//
//  Created by admin on 10/9/25.
//

import Foundation

// MARK: - RECENT SEARCH MODEL
struct RecentSearch: Identifiable,Hashable {
    let id = UUID()
    let fromCode: String
    let fromCity: String
    let toCode: String
    let toCity: String
}

// Mapper nhỏ
extension RecentSearch {
    init(_ api: FlightSearchHistoryItem) {
        self.init(
            fromCode: api.orgAirportCode,
            fromCity: api.orgCityName,
            toCode: api.desAirportCode,
            toCity: api.desCityName
        )
    }
}
