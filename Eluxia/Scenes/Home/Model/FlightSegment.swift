//
//  FlightSegment.swift
//  Eluxia
//
//  Created by admin on 8/9/25.
//

import Foundation

// MARK: - Flight Segment
struct FlightSegment: Identifiable, Equatable {
    var id: UUID = UUID()
    var fromCode: String
    var fromCity: String
    var toCode: String
    var toCity: String
    var departDate: Date
    
    // Equatable để firstIndex(of:) hoạt động
    static func ==(lhs: FlightSegment, rhs: FlightSegment) -> Bool {
        lhs.id == rhs.id
    }
}

