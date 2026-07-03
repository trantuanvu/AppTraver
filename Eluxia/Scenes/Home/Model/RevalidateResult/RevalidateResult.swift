//
//  RevalidateResult.swift
//  Eluxia
//
//  Created by admin on 4/11/25.
//

import Foundation

// MARK: - Domain Models (tối giản, có thể mở rộng)
struct RevalidateResult {
    let expiredAt: Date
    let items: [String: RevalidationItem]   // key = id trong revalidationMap
}

struct RevalidationItem {
    let hasMealExtraService: Bool
    let holdAllowed: Bool
    let hasBaggageExtraService: Bool
    let paxNameCharacterLimit: Int
    let conversationId: String?
    let requiredFieldsToBook: [RequiredBookField]
    let totalFare: Money?
    let fareBreakdowns: [FareBreakdown]
    let extraServices: [ExtraService]       // domain của bạn (nếu đã có), tạm map đơn giản
    let passportMandatory: Bool
    let valid: Bool
    let departureDateTime: Date?
}

enum RequiredBookField: String {
    case passengerNationality = "PassengerNationality"
    case email = "Email"
    case title = "Title"
    case contactNumber = "ContactNumber"
    case other
}

struct Money {
    let amountBase: Double?
    let amountTax: Double?
    let amountTotal: Double?
    let currency: String?
}

struct FareBreakdown {
    let passengerType: String?
    let quantity: Int?
    let passengerFare: Money?
    let baggageInfo: [String]?
    let cabinBaggageInfo: [String]?
    let fareBasisCodes: [String]?
}
