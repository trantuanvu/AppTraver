//
//  APIErrorResponse.swift
//  Eluxia
//
//  Created by admin on 19/12/25.
//

import Foundation

struct APIErrorItem: Codable {
    let message: String
    let localizedMessage: String
    let code: String
}

struct APIErrorResponse: Codable {
    let success: Bool
    let errors: [APIErrorItem]?
    let code: String
    let message: String?
    let localizedMessage: String?
    let traceId: String?
    let currentTime: Int64?
}
