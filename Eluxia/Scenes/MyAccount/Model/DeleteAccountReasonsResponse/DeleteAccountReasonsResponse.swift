//
//  DeleteAccountReasonsResponse.swift
//  KFly
//
//  Created by admin on 18/6/26.
//



import Foundation

struct DeleteAccountReasonsResponse: Codable {

    let data: [DeleteReasonItem]
    let code: String?
    let message: String?
    let actionRequired: String?
    let localizedMessage: String?
    let errors: [APIErrorItem]?
    let currentTime: Int64?
    let traceId: String?
    let success: Bool
}


struct DeleteReasonItem: Codable, Identifiable {

    let id: String
    let code: String?
    let label: String?
    let sortOrder: Int?
}
