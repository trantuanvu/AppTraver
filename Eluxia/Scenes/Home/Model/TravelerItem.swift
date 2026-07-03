//
//  TravelerItem.swift
//  Eluxia
//
//  Created by admin on 4/9/25.
//

import Foundation
// MARK: - Model
struct TravelerItem: Identifiable {
    let id = UUID()
    let image: String
    let label: String
    let subtitle: String
    var value: Int
}
