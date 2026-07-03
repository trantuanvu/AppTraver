////
////  PriceDetailsEnvelope.swift
////  Eluxia
////
////  Created by admin on 8/11/25.
////
//
//
//
//// ✅ NEW: Response models for priceDetails
//import Foundation
//
//public struct PriceDetailsEnvelope: Decodable {
//    public let success: Bool
//    public let data: PriceDetailsData
//    public let currentTime: Int64?
//    public let traceId: String?
//}
//
//public struct PriceDetailsData: Decodable {
//    public let priceDetails: [PriceLine]
//    public let baggageQuantity: Int
//    public let baggageTotalAmount: Double
//    public let mealQuantity: Int
//    public let mealTotalAmount: Double
//    public let originalAmount: Double
//    public let serviceFee: Double
//    public let totalAmount: Double
//    public let currencyCode: String
//}
//
//public struct PriceLine: Decodable {
//    public let passengerType: String
//    public let baseFare: Double
//    public let taxesFee: Double
//    public let subtotalPrice: Double
//    public let quantity: Int
//    public let currencyCode: String
//    public let totalPrice: Double
//}



import Foundation

// Response model for priceDetails API
public struct PriceDetailsEnvelope: Decodable {
    public let success: Bool
    public let data: PriceDetailsData? // Optional to handle error responses
    public let code: String?           // Error code (if any)
    public let message: String?        // Error message (if any)
    public let localizedMessage: String? // Localized error message (if any)
    public let errors: [CommonAPIErrorDetails]? // Optional, contains error details if available
    public let currentTime: Int64?
    public let traceId: String?
}

public struct PriceDetailsData: Decodable {
    public let priceDetails: [PriceLine]
    public let baggageQuantity: Int
    public let baggageTotalAmount: Double
    public let mealQuantity: Int
    public let mealTotalAmount: Double
    public let originalAmount: Double
    public let serviceFee: Double
    public let totalAmount: Double
    public let currencyCode: String
}

public struct PriceLine: Decodable {
    public let passengerType: String
    public let baseFare: Double
    public let taxesFee: Double
    public let subtotalPrice: Double
    public let quantity: Int
    public let currencyCode: String
    public let totalPrice: Double
}

// Error details model
public struct PriceAPIErrorDetails: Decodable {
    public let code: String
    public let message: String
    public let localizedMessage: String
    public let field: String?
}
