//
//  FlightItemTabDetail.swift
//  Eluxia
//
//  Created by admin on 20/9/25.
//

import SwiftUI
import Foundation

struct FlightItemTabDetail: Identifiable ,Equatable{
    let id = UUID()
    let departureTime: String
    let departureDate: String
    let departureCity: String
    let departureCode: String
    let departureAirport: String
    
    let duration: String
    
    let airlineLogo: String
    let airlineName: String
    let cabinClass: String
    let flightNumber: String
    let equipment: String
    let cabinBaggage: String
    let checkedBaggage: String
    
    let arrivalTime: String
    let arrivalDate: String
    let arrivalCity: String
    let arrivalCode: String
    let arrivalAirport: String
    
    let layoverInfo: String?
}


