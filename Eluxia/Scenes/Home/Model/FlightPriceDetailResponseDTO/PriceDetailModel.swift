//
//  PriceDetailModel.swift
//  Eluxia
//
//  Created by admin on 22/9/25.
//

import Foundation

struct PriceDetailModel: Identifiable, Hashable {
    let id = UUID()
    let passengerType: String     // "ADT" | "CHD" | "INF"
    let quantity: Int
    let currencyCode: String
    let baseFare: Double          // per passenger
    let taxes: Double             // per passenger
}

struct AddOnModel: Identifiable {
    let id = UUID()
    let title: String
    let subtitle: String
    let imageName: String
    let quantity: Int
    let price: Double
    let currencyCode: String
}
