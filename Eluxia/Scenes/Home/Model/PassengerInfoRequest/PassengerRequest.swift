//
//  PassengerRequest.swift
//  Eluxia
//
//  Created by admin on 10/11/25.
//
import Foundation

public struct PassengerRequest: Encodable {
    public let passengerType: String
    public let title: String
    public let firstName: String
    public let lastName: String
    public let dateOfBirth: String // Format: dd/MM/yyyy
    public let countryCode: String
    public let idCardPassportNo: String
    public let passportNo: String?
    public let passportIssueCountryCode: String?
    public let passportExpiryDate: String? // Format: dd/MM/yyyy
    public let extraServices: [ExtraServiceRequest]

    public init(passengerType: String, title: String, firstName: String, lastName: String, dateOfBirth: String, countryCode: String, idCardPassportNo: String, passportNo: String?, passportIssueCountryCode: String?, passportExpiryDate: String?, extraServices: [ExtraServiceRequest]) {
        self.passengerType = passengerType
        self.title = title
        self.firstName = firstName
        self.lastName = lastName
        self.dateOfBirth = dateOfBirth
        self.countryCode = countryCode
        self.idCardPassportNo = idCardPassportNo
        self.passportNo = passportNo
        self.passportIssueCountryCode = passportIssueCountryCode
        self.passportExpiryDate = passportExpiryDate
        self.extraServices = extraServices
    }
    enum CodingKeys: String, CodingKey {
        case passengerType
        case title
        case firstName
        case lastName
        case dateOfBirth
        case countryCode
        case idCardPassportNo
        case passportNo
        case passportIssueCountryCode
        case passportExpiryDate
        case extraServices
    }

    public func encode(to encoder: Encoder) throws {

        var c = encoder.container(
            keyedBy: CodingKeys.self
        )

        try c.encode(passengerType, forKey: .passengerType)
        try c.encode(title, forKey: .title)
        try c.encode(firstName, forKey: .firstName)
        try c.encode(lastName, forKey: .lastName)
        try c.encode(dateOfBirth, forKey: .dateOfBirth)
        try c.encode(countryCode, forKey: .countryCode)
        try c.encode(idCardPassportNo, forKey: .idCardPassportNo)
        try c.encode(extraServices, forKey: .extraServices)

        // 🟢 FIX
        try c.encodeIfPresent(passportNo, forKey: .passportNo)

        try c.encodeIfPresent(
            passportIssueCountryCode,
            forKey: .passportIssueCountryCode
        )

        try c.encodeIfPresent(
            passportExpiryDate,
            forKey: .passportExpiryDate
        )
    }
}
