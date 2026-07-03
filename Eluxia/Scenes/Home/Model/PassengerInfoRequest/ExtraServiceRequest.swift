//
//  ExtraServiceRequest.swift
//  Eluxia
//
//  Created by admin on 10/11/25.
//

import Foundation

public struct ExtraServiceRequest: Encodable {
    public let itineraryId: String
    public let serviceId: String
    
    public init(itineraryId: String, serviceId: String) {
        self.itineraryId = itineraryId
        self.serviceId = serviceId
    }
}
