//
//  SSESubscribeResponse.swift
//  Eluxia
//
//  Created by admin on 9/12/25.
//

import Foundation

struct SSESubscribeResponse: Codable {
    let event: String
    let data: String
}
