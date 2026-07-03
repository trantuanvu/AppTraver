//
//  UserProfileResponse.swift
//  Eluxia
//
//  Created by admin on 24/3/26.
//

import Foundation

public struct UserProfileResponse: Decodable {
    public let success: Bool
    public let code: String?
    public let message: String?
    public let localizedMessage: String?
    public let data: UserProfile?
    public let errors: [CommonAPIErrorDetails]?
    public let currentTime: Int64?
    public let traceId: String?
}

public struct UserProfile: Decodable {
    public let id: String?
    public let title: String?
    public let firstName: String?
    public let lastName: String?
    public let email: String?
    public let areaCode: String?
    public let phoneNumber: String?
}
