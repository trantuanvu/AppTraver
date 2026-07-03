

// MARK: - ConfirmBookingEnvelope
public struct ConfirmBookingEnvelope: Decodable, Equatable {
    public let success: Bool
    public let message: String?
    public let data: ConfirmBookingData?
    public let traceId: String?
    public let currentTime: Int64?

    enum CodingKeys: String, CodingKey {
        case success
        case message
        case data
        case traceId
        case currentTime
    }
}

// MARK: - ConfirmBookingData
public struct ConfirmBookingData: Decodable, Equatable {
    public let bookingInfo: BookingInfo?
    public let contactInfo: ContactInfo?
    public let flightSummary: [FlightSummary]?
    public let passengers: [Passenger]?
    public let bookingPriceDetail: BookingPriceDetail?
    public let paymentInfo: PaymentInfo?

    enum CodingKeys: String, CodingKey {
        case bookingInfo, contactInfo, flightSummary, passengers, bookingPriceDetail, paymentInfo
    }
}

extension ConfirmBookingData {
    static func simpleMap(
        passengers: [BookingSummaryData.Passenger]?,
        flightSummary: [FlightSummary]?,
        bookingPriceDetail: PriceDetailsData?
    ) -> ConfirmBookingData {

        let mappedPassengers = passengers?.map { p in
            Passenger(
                gender: p.gender,
                dob: p.dateOfBirth, // đổi dob -> dateOfBirth
                name: "\(p.firstName) \(p.lastName)", // map name từ firstName + lastName
                type: p.type,
                extraDetails: nil // nếu cần map chi tiết khác thì thêm sau
            )
        }

        let mappedPriceDetail = bookingPriceDetail.map { bd in
            BookingPriceDetail(
                serviceFee: bd.serviceFee,
                originalAmount: bd.originalAmount,
                currencyCode: bd.currencyCode,
                baggageQuantity: bd.baggageQuantity,
                mealTotalAmount: bd.mealTotalAmount,
                totalAmount: bd.totalAmount,
                priceDetails: bd.priceDetails.map { pd in
                    PriceDetail(
                        taxesFee: pd.taxesFee,
                        quantity: pd.quantity,
                        currencyCode: pd.currencyCode,
                        passengerType: pd.passengerType,
                        baseFare: pd.baseFare,
                        subtotalPrice: pd.subtotalPrice
                    )
                }
            )
        }

        return ConfirmBookingData(
            bookingInfo: nil,
            contactInfo: nil,
            flightSummary: flightSummary,
            passengers: mappedPassengers,
            bookingPriceDetail: mappedPriceDetail,
            paymentInfo: nil
        )
    }
}



// MARK: - BookingInfo
public struct BookingInfo: Decodable, Equatable {
    public let orderId: String?
    public let bookingStatus: String?

    enum CodingKeys: String, CodingKey {
        case orderId, bookingStatus
    }
}

// MARK: - ContactInfo
public struct ContactInfo: Decodable, Equatable {
    public let name: String?
    public let email: String?
    public let phoneNumber: String?

    enum CodingKeys: String, CodingKey {
        case name, email, phoneNumber
    }
}

//public struct ContactInfo: Decodable,Equatable {
//    public let id: String
//    public let title: String
//    public let firstName: String
//    public let lastName: String
//    public let fullName: String?
//    public let email: String
//    public let phoneNumber: String
//    public let countryCode: String
//    public let dialCode: String?
//}


// MARK: - Passenger
public struct Passenger: Decodable, Equatable {
    public let gender: String?
    public let dob: String?
    public let name: String?
    public let type: String?
    public let extraDetails: [ExtraDetail]?

    enum CodingKeys: String, CodingKey {
        case gender, dob, name, type, extraDetails
    }
}




// MARK: - ExtraDetail
public struct ExtraDetail: Decodable, Equatable {
    public let checkingBaggage: String?
    public let meals: [String]?
    public let orgAirportCode: String?
    public let desAirportCode: String?
    public let airlines: AirlineDetails?
    public let cabinBaggage: String?

    enum CodingKeys: String, CodingKey {
        case checkingBaggage, meals, orgAirportCode, desAirportCode, airlines, cabinBaggage
    }
}

// MARK: - AirlineDetails
public struct AirlineDetails: Decodable, Equatable {
    public let airlineInfos: [AirlineInfo]?
    public let iconLink: String?

    enum CodingKeys: String, CodingKey {
        case airlineInfos, iconLink
    }
}

// MARK: - AirlineInfo
public struct AirlineInfo: Decodable, Equatable {
    public let code: String?
    public let airlineAgency: String?
    public let agencyCode: String?
    public let name: String?
    public let iconLink: String?

    enum CodingKeys: String, CodingKey {
        case code, airlineAgency, agencyCode, name, iconLink
    }
}

// MARK: - BookingPriceDetail
public struct BookingPriceDetail: Decodable, Equatable {
    public let serviceFee: Double?
    public let originalAmount: Double?
    public let currencyCode: String?
    public let baggageQuantity: Int?
    public let mealTotalAmount: Double?
    public let totalAmount: Double?
    public let priceDetails: [PriceDetail]?

    enum CodingKeys: String, CodingKey {
        case serviceFee, originalAmount, currencyCode, baggageQuantity, mealTotalAmount, totalAmount, priceDetails
    }
}

// MARK: - PriceDetail
public struct PriceDetail: Decodable, Equatable {
    public let taxesFee: Double?
    public let quantity: Int?
    public let currencyCode: String?
    public let passengerType: String?
    public let baseFare: Double?
    public let subtotalPrice: Double?

    enum CodingKeys: String, CodingKey {
        case taxesFee, quantity, currencyCode, passengerType, baseFare, subtotalPrice
    }
}

// MARK: - FlightSummary
public struct FlightSummary: Decodable, Equatable {
    public let id: String?
    public let bookingCode: String?
    public let originAirport: AirportInfo?
    public let destinationAirport: AirportInfo?
    public let departureTime: String?
    public let arrivalTime: String?
    public let airlines: FlightAirlines?
    public let fareRule: [FareRule]?
    public let flightSegments: [FlightSegment1]?
    public let itineraryType: ItineraryType?

    enum CodingKeys: String, CodingKey {
        case  id,bookingCode, originAirport, destinationAirport, departureTime, arrivalTime, airlines, fareRule, flightSegments, itineraryType
    }
}

// MARK: - AirportInfo
public struct AirportInfo: Decodable, Equatable {
    public let airportCode: String?
    public let airportName: String?
    public let cityName: String?

    enum CodingKeys: String, CodingKey {
        case airportCode, airportName, cityName
    }
}

// MARK: - FlightAirlines
public struct FlightAirlines: Decodable, Equatable {
    public let iconLink: String?
    public let airlineInfos: [AirlineInfo]?

    enum CodingKeys: String, CodingKey {
        case iconLink, airlineInfos
    }
}

// MARK: - FareRule
public struct FareRule: Decodable, Equatable {
    public let destinationAirport: AirportInfo?
    public let originAirport: AirportInfo?
    public let ruleDetailResList: [RuleDetail]?

    enum CodingKeys: String, CodingKey {
        case destinationAirport, originAirport, ruleDetailResList
    }
}

// MARK: - RuleDetail
public struct RuleDetail: Decodable, Equatable {
    public let rules: String?
    public let category: String?

//    enum CodingKeys: String, CodingKey {
//        case rules, category
//    }
    enum CodingKeys: String, CodingKey {
        case rules = "Rules"
        case category = "Category"
    }
}

// MARK: - FlightSegment
public struct FlightSegment1: Decodable, Equatable {
    public let operatingCarrierCode: String?
    public let cabinName: String?
    public let marketingCarrierCode: String?
    public let layover: Int?
    public let departureTime: String?
    public let arrivalTime: String?
    public let originAirport: AirportInfo?
    public let destinationAirport: AirportInfo?
    public let duration: Int?
    public let stops: Int?
    public let marketingFlightNumber: String?
    public let equipment: String?
    
    // 🔥 THÊM MỚI
      public let checkingBaggage: BaggageInfo?
      public let cabinBaggage: BaggageInfo?

    enum CodingKeys: String, CodingKey {
        case operatingCarrierCode,cabinName, layover, departureTime, arrivalTime, originAirport, destinationAirport, duration, stops, marketingFlightNumber, equipment,checkingBaggage,cabinBaggage,marketingCarrierCode
    }
}

// MARK: - BaggageInfo
public struct BaggageInfo: Decodable, Equatable {
    public let type: String?
    public let value: String?

    enum CodingKeys: String, CodingKey {
        case type, value
    }
}


// MARK: - PaymentInfo
public struct PaymentInfo: Decodable, Equatable {
    public let paymentStatus: String?
    public let paymentMethod: String?
    public let gatewayName: String?

    enum CodingKeys: String, CodingKey {
        case paymentStatus, paymentMethod,gatewayName
    }
}

// MARK: - ConfirmBookingState
enum ConfirmBookingState: Equatable {
    case idle
    case loading
    case success(ConfirmBookingData)
    case error(String)

    static func == (lhs: ConfirmBookingState, rhs: ConfirmBookingState) -> Bool {
        switch (lhs, rhs) {
        case (.idle, .idle), (.loading, .loading):
            return true
        case (.error(let leftError), .error(let rightError)):
            return leftError == rightError
        case (.success(let leftData), .success(let rightData)):
            return leftData == rightData
        default:
            return false
        }
    }
}
