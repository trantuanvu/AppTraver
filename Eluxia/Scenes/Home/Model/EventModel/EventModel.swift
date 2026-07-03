//
//  EventModel.swift
//  Eluxia
//
//  Created by admin on 9/12/25.
//

import Foundation

struct EventModel: Identifiable {
    let id = UUID()
    let eventName: String
    let dataPayload: String
    let timestamp: String
}
