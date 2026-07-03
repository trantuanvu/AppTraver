// PassengerInfoResponse.swift

import Foundation

public struct PassengerInfoResponse: Decodable {
    public let success: Bool
    public let code: String?
    public let message: String?
    public let localizedMessage: String?
    public let errors: [CommonAPIErrorDetails]?
    public let data: PassengerInfoData?
    public let traceId: String?
    public let currentTime: Int64?
 


    public struct APIErrorDetails: Decodable {
        public let code: String
        public let message: String
        public let localizedMessage: String
        public let field: String?
    }

    public struct PassengerInfoData: Decodable {
        public let contact: ContactInfo
        public let passengers: [Passenger]
        public let expiresInSeconds: Int?

        public struct ContactInfo: Decodable {
            public let id: String
            public let title: String
            public let firstName: String
            public let lastName: String
            public let fullName: String?   
            public let email: String
            public let phoneNumber: String
            public let countryCode: String
            public let dialCode: String?
        }

        public struct Passenger: Decodable {
            public let id: String?
            public let type: String?
            public let gender: String?
            public let title: String?
            public let firstName: String?
            public let lastName: String?
            public let dateOfBirth: String?
            public let countryCode: String?
            public let idCardPassportNo: String?
            public let passportNo: String?
            public let passportIssueCountryCode: String?
            public let passportExpiryDate: String?
        }
    }
}
