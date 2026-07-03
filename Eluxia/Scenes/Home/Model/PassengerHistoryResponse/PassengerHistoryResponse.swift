//
//  PassengerHistoryResponse.swift
//  Eluxia
//
//  Created by admin on 24/3/26.
//



import Foundation

public struct PassengerHistoryResponse: Decodable {
    public let success: Bool
    public let code: String?
    public let message: String?
    public let localizedMessage: String?
    public let data: [PassengerHistoryItem]?
    public let errors: [CommonAPIErrorDetails]?
    public let currentTime: Int64?
    public let traceId: String?
}

public struct PassengerHistoryItem: Decodable, Identifiable {
    public let id: String

    public let type: String?
    public let gender: String
    public let title: String

    public let firstName: String
    public let lastName: String

    public let dateOfBirth: String

    public let countryCode: String
    public let countryName: String?

    public let idCardPassportNo: String?
    public let passportNo: String?

    public let passportIssueCountryCode: String?
    public let passportIssueCountryName: String?

    public let passportExpiryDate: String?

    public let extraServiceMap: [String: [PassengerExtraService]]?

    // 👉 tiện dùng cho dropdown
    public var fullName: String {
        "\(firstName) \(lastName)"
    }
}

// MARK: - Extra Service
public struct PassengerExtraService: Decodable {
    public let serviceType: String
    public let serviceCode: String
    public let serviceName: String
    public let serviceBehavior: String
    public let checkInType: String
    public let flightDesignator: String
    public let mandatory: Bool
    public let relation: String
    public let amount: Double
    public let currencyCode: String
    public let totalBaggage: String?
}
