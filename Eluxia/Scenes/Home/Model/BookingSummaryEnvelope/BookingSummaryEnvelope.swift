
import Foundation

public struct BookingSummaryEnvelope: Decodable {
    public let success: Bool
    public let data: BookingSummaryData?
    public let code: String?
    public let message: String?
    public let localizedMessage: String?
    public let errors: [CommonAPIErrorDetails]?
    public let traceId: String?
    public let currentTime: Int64?

    public init(success: Bool, data: BookingSummaryData?, code: String?, message: String?, localizedMessage: String?, errors: [CommonAPIErrorDetails]?, traceId: String?, currentTime: Int64?) {
        self.success = success
        self.data = data
        self.code = code
        self.message = message
        self.localizedMessage = localizedMessage
        self.errors = errors
        self.traceId = traceId
        self.currentTime = currentTime
    }
}

public struct BookingSummaryData: Decodable {

    public let id: String
    public let bookingCode: String

    public let contactInfo: ContactInfo?
    public let passengers: [Passenger]?

    public let bookingPriceDetail: PriceDetailsData?

    public let totalAmount: Double?
    public let originalAmount: Double?
    public let serviceFee: Double?

    public let status: String?
    public let paymentStatus: String?
    public let expiresInSeconds: Int?

    public let flightSummary: [FlightSummary]?

    public init(id: String, bookingCode: String, contactInfo: ContactInfo?, passengers: [Passenger]?, bookingPriceDetail: PriceDetailsData?, totalAmount: Double?, originalAmount: Double?, serviceFee: Double?, status: String?, paymentStatus: String?, expiresInSeconds: Int?, flightSummary: [FlightSummary]?) {
        self.id = id
        self.bookingCode = bookingCode
        self.contactInfo = contactInfo
        self.passengers = passengers
        self.bookingPriceDetail = bookingPriceDetail
        self.totalAmount = totalAmount
        self.originalAmount = originalAmount
        self.serviceFee = serviceFee
        self.status = status
        self.paymentStatus = paymentStatus
        self.expiresInSeconds = expiresInSeconds
        self.flightSummary = flightSummary
    }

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

        public init(id: String, title: String, firstName: String, lastName: String, fullName: String?, email: String, phoneNumber: String, countryCode: String, dialCode: String?) {
            self.id = id
            self.title = title
            self.firstName = firstName
            self.lastName = lastName
            self.fullName = fullName
            self.email = email
            self.phoneNumber = phoneNumber
            self.countryCode = countryCode
            self.dialCode = dialCode
        }
    }

    public struct Passenger: Decodable {
        public let id: String
        public let type: String
        public let gender: String
        public let title: String
        public let firstName: String
        public let lastName: String
        public let dateOfBirth: String
        public let countryCode: String
        public let idCardPassportNo: String?
        public let passportNo: String?
        public let passportIssueCountryCode: String?
        public let passportExpiryDate: String?
        public let extraServiceMap: [String: [PassengerExtraService]]?

        public init(id: String, type: String, gender: String, title: String, firstName: String, lastName: String, dateOfBirth: String, countryCode: String, idCardPassportNo: String?, passportNo: String?, passportIssueCountryCode: String?, passportExpiryDate: String?,extraServiceMap: [String: [PassengerExtraService]]?) {
            self.id = id
            self.type = type
            self.gender = gender
            self.title = title
            self.firstName = firstName
            self.lastName = lastName
            self.dateOfBirth = dateOfBirth
            self.countryCode = countryCode
            self.idCardPassportNo = idCardPassportNo
            self.passportNo = passportNo
            self.passportIssueCountryCode = passportIssueCountryCode
            self.passportExpiryDate = passportExpiryDate
            self.extraServiceMap = extraServiceMap
        }
    }
}
