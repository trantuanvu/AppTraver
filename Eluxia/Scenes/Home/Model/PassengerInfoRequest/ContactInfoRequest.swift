//
//  ContactInfoRequest.swift
//  Eluxia
//
//  Created by admin on 10/11/25.
//

import Foundation

public struct ContactInfoRequest: Encodable {
    public let title: String
    public let firstName: String
    public let lastName: String
    public let email: String
    public let phoneNumber: String
    public let countryCode: String
    public let areaCode: String?      // ✅ NEW OPTIONAL
    public let postalCode: String? 
}
