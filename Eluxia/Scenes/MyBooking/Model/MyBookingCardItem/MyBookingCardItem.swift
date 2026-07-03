
// MyBookingCardItem.swift

import Foundation

public struct MyBookingCardItem: Identifiable, Equatable {
    public let id: String

    // Header
    public let orderIdText: String        // "Order ID:"
    public let orderCode: String          // "BK_17643..."
    public let paymentStatusText: String  // "Paid"
    public let paymentStatusColorHex: String

    public let bookedDateLabel: String    // "Booked Date:"
    public let bookedDateText: String     // "28/11/2025"

    // Airline + route
    public let airlineName: String
    public let airlineLogoURL: String?
    public let originCode: String
    public let originCity: String
    public let destinationCode: String
    public let destinationCity: String

    public let departureTimeText: String  // "03:05"
    public let departureDateText: String  // "28/11/2025"
    public let arrivalTimeText: String    // "05:15"
    public let arrivalDateText: String    // "28/11/2025"

    public let durationText: String       // "2h 10m"
    public let stopsText: String          // "Direct" / "1 stop"

    // Status chip
    public let bookingStatusText: String
    public let bookingStatusColorHex: String

    // Total price
    public let totalAmountText: String    // "102.50 USD"

    // Buttons
    public let showContinuePaymentButton: Bool
    public let showViewDetailsButton: Bool
    public let showCancelBookingButton: Bool   // 🔥 NEW
    public let showPendingCancelBanner: Bool   // 🔥 NEW: dùng cho banner vàng
    
    // 🔥 FLIGHTS
      public let flights: [MyBookingFlightItem]
    
}



