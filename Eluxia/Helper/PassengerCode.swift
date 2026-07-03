//
//  PassengerCode.swift
//  Eluxia
//
//  Created by admin on 12/10/25.
//


// PassengerCode.swift
import Foundation

enum PassengerCode: String, Codable {
    case ADT, CHD, INF

    var displayName: String {
        switch self {
        case .ADT: return "Adult"
        case .CHD: return "Child"
        case .INF: return "Infant"
        }
    }
}
