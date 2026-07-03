//
//  SyncPaymentEnvelope.swift
//  KFly
//
//  Created by admin on 29/6/26.
//

import Foundation


public struct SyncPaymentEnvelope: Codable {

    public let code: String?
    public let message: String?
    public let localizedMessage: String?
    public let success: Bool
    public let data: String?
    public let errors: [SyncPaymentError]?
    public let traceId: String?
    public let currentTime: Int64?
}

public struct SyncPaymentError: Codable {

    public let message: String?
    public let localizedMessage: String?
    public let field: String?
}
