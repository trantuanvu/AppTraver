//
//  UpPriceQuery.swift
//  Eluxia
//
//  Created by admin on 14/10/25.
//


// UpPriceQuery.swift
import Foundation


struct UpPriceQuery: Hashable,Equatable {
    let flightId: String
    let searchId: String
    let itinerary: ItineraryType
}
