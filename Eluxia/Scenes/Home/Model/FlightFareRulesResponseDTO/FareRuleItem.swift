//
//  FareRuleItem.swift
//  Eluxia
//
//  Created by admin on 22/9/25.
//

import Foundation

struct FareRuleItem: Identifiable {
    let id = UUID()
    let category: String
    let rules: String
    
    var isLink: Bool {
        rules.starts(with: "http://") || rules.starts(with: "https://")
    }
    var url: URL? { rules._fr_normalizedURL }
}
