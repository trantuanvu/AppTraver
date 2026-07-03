//
//  CancelPaymentEnvelope.swift
//  KFly
//
//  Created by admin on 11/6/26.
//


import Foundation

public struct CancelPaymentEnvelope: Codable {

    public let code: String?
    public let message: String?
    public let localizedMessage: String?
    public let success: Bool
    public let data: Bool?
    public let errors: [CancelPaymentError]?
    public let currentTime: Int64?
    public let traceId: String?
}

public struct CancelPaymentError: Codable {

    public let message: String?
    public let localizedMessage: String?
    public let field: String?
}
