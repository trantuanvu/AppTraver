//
//  SearchReturnFlightResponse.swift
//  Eluxia
//
//  Created by admin on 9/10/25.
//

import Foundation

// Response theo payload bạn gửi
struct SearchReturnFlightResponse: Decodable {
    let isSuccess: Bool
    let message: String
    let data: SearchData         // Reuse struct đang dùng cho search thường
}

