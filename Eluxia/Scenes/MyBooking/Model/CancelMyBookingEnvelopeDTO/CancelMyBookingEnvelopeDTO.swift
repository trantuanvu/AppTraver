//
//  CancelMyBookingEnvelopeDTO.swift
//  Eluxia
//
//  Created by admin on 3/12/25.
//



import Foundation

public struct CancelMyBookingEnvelopeDTO: Decodable {
    public let success: Bool
    public let data: CancelMyBookingDataDTO?
    public let currentTime: Int64?
    public let traceId: String?
}

public struct CancelMyBookingDataDTO: Decodable {
    public let bookingId: String
    public let bookingCode: String
    public let itineraries: [CancelMyBookingItineraryDTO]
}

public struct CancelMyBookingItineraryDTO: Decodable {
    public let bookingCode: String
    public let airlines: MyBookingAirlinesDTO
    public let originAirport: MyBookingAirportDTO
    public let destinationAirport: MyBookingAirportDTO
    public let departureTime: String
    public let arrivalTime: String
    public let stops: Int
    public let stopType: String
    public let duration: Int
    public let itineraryType: ItineraryType?
    public let id: String
    public let cancelAllowed: Bool
    public let passengers: [CancelMyBookingPassengerDTO]
}

public struct CancelMyBookingPassengerDTO: Decodable {
    public let id: String
    public let fullName: String
    public let title: String
    public let type: String
    public let cancelFee: String
    public let estimateRefundAmount: String
    public let status: String
    public let cancelAllowed: Bool
}

