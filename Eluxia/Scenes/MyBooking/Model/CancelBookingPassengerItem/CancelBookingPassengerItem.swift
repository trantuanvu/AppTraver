//
//  CancelBookingPassengerItem.swift
//  Eluxia
//
//  Created by admin on 3/12/25.
//

// CancelBookingUIModels.swift
// Eluxia

import Foundation

struct CancelBookingScreenModel {
    let bookingId: String
    let bookingCode: String
    let flights: [CancelBookingFlightItem]
}

struct CancelBookingFlightItem: Identifiable {
    let id: String
    let bookingCode: String
    let itineraryType: ItineraryType?

    let airlineName: String
    let airlineLogoURL: String?

    let originCode: String
    let originCity: String
    let destinationCode: String
    let destinationCity: String

    let departureDateText: String
    let departureTimeText: String
    let arrivalDateText: String
    let arrivalTimeText: String

    let durationText: String
    let stopsText: String
    
    let segmentText: String        // 👈 NEW: "Depart" / "Return"

    let cancelAllowed: Bool
    var isSelected: Bool

    var passengers: [CancelBookingPassengerItem]
}

struct CancelBookingPassengerItem: Identifiable {
    let id: String
    let fullName: String
    let title: String
    let typeCode: String
    let typeText: String

    // Numeric value để tính toán
    let cancelFee: Double
    let estimateRefund: Double

    // Text đã format để show UI
    let cancelFeeText: String
    let estimateRefundText: String

    let status: String
    let cancelAllowed: Bool
    var isSelected: Bool
}


/// Lý do hủy – hardcode list như UI
enum CancelReason: String, CaseIterable, Identifiable {
    case changeOfTravelPlans
    case medicalEmergency
    case flightScheduleConflict
    case foundBetterAlternative
    case personalReasons
    case weatherConcerns
    case visaIssues
    case other

    var id: String { rawValue }

    var title: String {
        switch self {
        case .changeOfTravelPlans:     return "Change of travel plans"
        case .medicalEmergency:        return "Medical emergency"
        case .flightScheduleConflict:  return "Flight schedule conflict"
        case .foundBetterAlternative:  return "Found better alternative"
        case .personalReasons:         return "Personal reasons"
        case .weatherConcerns:         return "Weather concerns"
        case .visaIssues:              return "Visa/documentation issues"
        case .other:                   return "Other"
        }
    }
}
