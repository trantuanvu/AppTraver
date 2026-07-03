//
//  PaymentCheckoutRequest.swift
//  Eluxia
//
//  Created by admin on 12/11/25.
//

import Foundation

public struct PaymentCheckoutRequest: Codable {
    public let gateway: String        // "Paypal"
    public let orderType: String      // "Flight"
    public let orderKey: String       // bookingId
    public init(gateway: String, orderType: String, orderKey: String) {
        self.gateway = gateway
        self.orderType = orderType
        self.orderKey = orderKey
    }
}

