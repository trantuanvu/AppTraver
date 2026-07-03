//
//  ResetPasswordNewResponse.swift
//  Eluxia
//
//  Created by admin on 24/12/25.
//

import Foundation

struct ResetPasswordNewResponse: Decodable {
    let data: Bool
    let success: Bool
    let message: String?
    let localizedMessage: String?
}
