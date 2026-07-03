//
//  MyBookingFlightItem.swift
//  Eluxia
//
//  Created by admin on 3/2/26.
//

import Foundation

public struct MyBookingFlightItem: Identifiable, Equatable {
    public let id: String

    public let airlineName: String
    public let airlineLogoURL: String?

    public let originCode: String
    public let originCity: String
    public let destinationCode: String
    public let destinationCity: String

    public let departureDateText: String
    public let departureTimeText: String
    public let arrivalDateText: String
    public let arrivalTimeText: String

    public let durationText: String
    public let stopsText: String

    public let flightStatusText: String
    public let flightStatusColorHex: String
    
    public let showStatus: Bool   // 🔥 NEW
}
