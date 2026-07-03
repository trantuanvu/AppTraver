//
//  PassengerInfoRequest.swift
//  Eluxia
//
//  Created by admin on 10/11/25.
//

import Foundation

public struct PassengerInfoRequest: Encodable {
    public let contact: ContactInfoRequest
    public let passengers: [PassengerRequest]

    public init(contact: ContactInfoRequest, passengers: [PassengerRequest]) {
        self.contact = contact
        self.passengers = passengers
    }
}
