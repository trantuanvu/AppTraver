//
//  CabinBaggageParser.swift
//  Eluxia
//
//  Created by admin on 9/3/26.
//


// CabinBaggageParser.swift
import Foundation

struct CabinBaggageParser {
    
    static func displayText(from cabin: String?) -> String {
        guard let cabin else { return "" }

        let upper = cabin.uppercased()

        switch upper {
        case "SB":
            return "Small bag only"
        case "1PC":
            return "One bag included"
        case "2PC":
            return "Two bags included"
        default:
            // Nếu chứa KG → 7KG, 10KG
            if upper.contains("KG") {
                let digits = upper.replacingOccurrences(of: "KG", with: "")
                    .trimmingCharacters(in: .whitespaces)
                if let kg = Int(digits) {
                    return "\(kg) kg"
                }
            }
            return upper
        }
    }
}
