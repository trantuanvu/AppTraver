//
//  OTPModel.swift
//  Eluxia
//
//  Created by admin on 19/8/25.
//

import Foundation

struct OTPModel<T: Codable>: Codable {
    let isSuccess: Bool
    let message: String
    let data: T
}
