//
//  PriceDetailsRequest.swift
//  Eluxia
//
//  Created by admin on 8/11/25.
//

// ✅ NEW: Request models for booking/{bookingId}/priceDetails
import Foundation

public struct PriceDetailsRequest: Encodable {
    public let extraServices: [PriceDetailsItem]
    public init(extraServices: [PriceDetailsItem]) {
        self.extraServices = extraServices
    }
}

public struct PriceDetailsItem: Encodable, Equatable {
    public let itineraryId: String
    public let serviceId: String
    public let quantity: Int
    public init(itineraryId: String, serviceId: String, quantity: Int) {
        self.itineraryId = itineraryId
        self.serviceId = serviceId
        self.quantity = quantity
    }
}

