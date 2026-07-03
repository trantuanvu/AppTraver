



// RevalidateDTO.swift
import Foundation

struct RevalidateEnvelopeDTO: Decodable {
    let success: Bool
    let data: RevalidateDataDTO?
    let currentTime: Int64?
    let traceId: String?
    // 🔥 Thêm mấy field chuẩn của backend (nếu có)
      let code: String?
      let message: String?
      let localizedMessage: String?
      let errors: [CommonAPIErrorDetails]?
}

struct RevalidateDataDTO: Decodable {
    let revalidationMap: [String: RevalidationDetailDTO]
    let expiredAt: String
    let expiresInSeconds: Int?
}

struct RevalidationDetailDTO: Decodable {
    // ✅ NEW flags có thể vắng mặt ở bản cũ -> để Optional
    let hasMealExtraService: Bool?
    let hasBaggageExtraService: Bool?
    let holdAllowed: Bool?
    let totalFare: FareDTO?
    let conversation: String?
    let fareBreakdowns: [FareBreakdownDTO]
    let valid: Bool?
    let paxNameCharacterLimit: Int?
    let passportMandatory: Bool?   // ✅ Optional (bản cũ/ mới)
    let departureDateTime: String? // ✅ Có bản có 'Z', có bản không
    let requiredFieldsToBook: [String]?

    enum CodingKeys: String, CodingKey {
        case hasMealExtraService
        case hasBaggageExtraService
        case holdAllowed
        case totalFare
        case conversation
        case fareBreakdowns
        case valid
        case paxNameCharacterLimit
        case passportMandatory
        case departureDateTime
        case requiredFieldsToBook
    }
}

struct FareDTO: Decodable {
    let currencyCode: String
    let base: Double
    let tax: Double
    let total: Double
}

struct FareBreakdownDTO: Decodable {
    let baggageInfo: [String]
    let passengerType: String
    let quantity: Int
    let passengerFare: FareDTO?
    let penaltiesInfo: [PenaltyDTO]?
    let fareBasisCodes: [String]
    let cabinBaggageInfo: [String]
}

struct PenaltyDTO: Decodable {
    let Allowed: Bool?
    let CurrencyCode: String?
    let Amount: String?
    let PenaltyType: String?
}
