//
//  CustomerInfoModel.swift
//  Eluxia
//
//  Created by admin on 19/8/25.
//

import Foundation
struct CustomerInfoModel: Codable {
    
    var areaCode : String
    var avatarUrl: String
    var countryCode: String
    var createdAt: String
    var email: String
    var emailVerification: Bool
    var googleUserId: String
    var isActive :Bool
    var lastLogin: String
    var name: String
    var phoneNumber: String
    var postCode: String
}
