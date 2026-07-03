//
//  FlightSearchHistoryItem.swift
//  Eluxia
//
//  Created by admin on 4/10/25.
//

import Foundation
// Item gốc từ API
struct FlightSearchHistoryItem: Decodable, Identifiable, Equatable {
    // API không trả id ⇒ tạo id tạm theo org/to code-city để ForEach hoạt động ổn
    var id: String { "\(orgAirportCode)|\(desAirportCode)|\(orgCityName)|\(desCityName)" }

    let orgCityName: String
    let orgAirportCode: String
    let desAirportCode: String
    let desCityName: String
}

// Response chuẩn style dự án
struct FlightSearchHistoryResponse: Decodable {
    let isSuccess: Bool
    let message: String
    let data: [FlightSearchHistoryItem]?
}
