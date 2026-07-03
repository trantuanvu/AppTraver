//
//  ExtraServiceDTO.swift
//  Eluxia
//
//  Created by admin on 1/11/25.
//

// ExtraServicesDTO.swift
import Foundation

struct ExtraServicesEnvelope: Decodable {
    let success: Bool
    let data: [String: [ExtraServiceDTO]]
    let currentTime: Int64?
    let traceId: String?
}

struct ExtraServiceDTO: Decodable {
    // Header-only fields (khi API trả dòng header)
    let nameNumber: Int?
    let type: String?
    let checking: String?
    let cabin: String?
    let mandatory: Bool?

    // Real item fields
    let behavior: String?
    let checkInType: String?
    let serviceName: String?
    let flightDesignator: String?
    let relation: String?
    let amount: Double?
    let currencyCode: String?
    let serviceId: String?
}

