//
//  MyBookingListEnvelopeDTO.swift
//  Eluxia
//
//  Created by admin on 27/11/25.
//

// MyBookingDTO.swift

import Foundation

public struct MyBookingListEnvelopeDTO: Decodable {
    public let success: Bool
    public let data: MyBookingListDataDTO
    public let currentTime: Int64?
    public let traceId: String?
}

public struct MyBookingListDataDTO: Decodable {
    public let bookings: [MyBookingDTO]
    public let page: MyBookingPageDTO
}

public struct MyBookingPageDTO: Decodable {
    public let page: Int
    public let pageSize: Int
    public let totalItems: Int
    public let totalPages: Int
}

public struct MyBookingDTO: Decodable, Identifiable {
    public let id: String
    public let orderId: String
    public let bookingDate: String
    public let totalAmount: String
    public let currencyCode: String
    public let status: BookingStatus?
    public let paymentStatus: PaymentStatus?
    public let cancelAllowed: Bool
    public let pendingToPayment: Bool
    public let pendingToCancel: Bool?
    public let itineraries: [MyBookingItineraryDTO]
    public let airTripType: String
}


public struct MyBookingItineraryDTO: Decodable, Identifiable {
    public let id: String
    public let bookingCode: String?
    public let airlines: MyBookingAirlinesDTO
    public let originAirport: MyBookingAirportDTO
    public let destinationAirport: MyBookingAirportDTO
    public let departureTime: String
    public let arrivalTime: String
    public let stops: Int
    public let stopType: String
    public let duration: Int
    public let cancelAllowed: Bool

    // ❗ Các field BE chưa chắc gửi → để optional
    public let cancelFee: String?          // <- đổi sang optional
    public let totalAmount: String?        // <- optional

    // BE dùng status khác (DRAFT, CONFIRMED, ...) -> dùng String hoặc enum riêng
    public let status: String              // <- hoặc BookingItineraryStatus

    // PaymentStatus có thể null -> optional
    public let paymentStatus: PaymentStatus?
}



public struct MyBookingAirlinesDTO: Decodable {
    public let iconLink: String?
    public let airlineInfos: [MyBookingAirlineInfoDTO]
}

public struct MyBookingAirlineInfoDTO: Decodable {
    public let name: String
    public let code: String
    public let iconLink: String?
    public let airlineAgency: String?
    public let agencyCode: String?
}

public struct MyBookingAirportDTO: Decodable {
    public let airportCode: String
    public let airportName: String
    public let cityName: String
}

