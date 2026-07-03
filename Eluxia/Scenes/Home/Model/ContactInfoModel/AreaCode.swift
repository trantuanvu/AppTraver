//
//  AreaCode.swift
//  Eluxia
//
//  Created by admin on 1/10/25.
//

import Foundation

struct AreaCode: Hashable {
    let code: String      // "+84"
    let country: String   // "Vietnam"
    let flag: String      // "flag_vn"
    let alpha2: String    // "VN"
    
    var compositeKey: String { "\(country)|\(code)" }
}
