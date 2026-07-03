//
//  SupportBookingFeeEnvelope.swift
//  Eluxia
//
//  Created by admin on 20/1/26.
//

// SupportBookingFeeEnvelope.swift
import Foundation

public struct SupportBookingFeeEnvelope: Decodable {

    public let code: String?
    public let message: String?
    public let localizedMessage: String?

    public let success: Bool

    public let data: Bool?   // ✅ FIX

    public let errors: [CommonAPIErrorDetails]?

    public let currentTime: Int64?
    public let traceId: String?
}
