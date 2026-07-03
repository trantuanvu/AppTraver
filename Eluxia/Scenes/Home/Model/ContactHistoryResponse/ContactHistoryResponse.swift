//
//  ContactHistoryResponse.swift
//  Eluxia
//
//  Created by admin on 23/3/26.
//

import Foundation

public struct ContactHistoryResponse: Decodable {
    public let success: Bool
    public let code: String?
    public let message: String?
    public let localizedMessage: String?
    public let data: [ContactHistoryItem]?
    public let errors: [CommonAPIErrorDetails]?
    public let currentTime: Int64?
    public let traceId: String?
}

public struct ContactHistoryItem: Decodable, Identifiable {
    public let id: String
    public let title: String
    public let firstName: String
    public let lastName: String
    public let fullName: String
    public let email: String
    public let phoneNumber: String
    public let countryCode: String
    public let dialCode: String?
    public let areaCode: String?
    public let postalCode: String?
}
