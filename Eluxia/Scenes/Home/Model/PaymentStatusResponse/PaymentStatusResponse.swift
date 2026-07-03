//
//  PaymentStatusResponse.swift
//  Eluxia
//
//  Created by admin on 12/11/25.
//

import Foundation

// This model will represent the API response for the payment status.
struct PaymentStatusResponse: Codable {
    let success: Bool
    let data: String  // The payment status (e.g., "UNPAID")
    let currentTime: Int64
    let traceId: String
}
