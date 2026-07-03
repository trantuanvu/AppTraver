//
//  DeleteAccountResponse.swift
//  KFly
//
//  Created by admin on 18/6/26.
//


import Foundation

struct DeleteAccountResponse: Codable {

    let data: Bool

    let code: String?

    let message: String?

    let actionRequired: String?

    let localizedMessage: String?

    let errors: [APIErrorItem]?

    let currentTime: Int64?

    let traceId: String?

    let success: Bool
}
