//
//  FilterOption.swift
//  Eluxia
//
//  Created by admin on 16/9/25.
//

import Foundation



struct FilterOption: Identifiable {
    let id: String
    let label: String
    let rightLabel: String?
    
    // Fix New: dùng để sort theo giá (cheapest price)
    let cheapestValue: Double?
    
    // Fix New: init có default cheapestValue để không phá code cũ
    init(id: String,
         label: String,
         rightLabel: String?,
         cheapestValue: Double? = nil) {
        self.id = id
        self.label = label
        self.rightLabel = rightLabel
        self.cheapestValue = cheapestValue
    }
}
