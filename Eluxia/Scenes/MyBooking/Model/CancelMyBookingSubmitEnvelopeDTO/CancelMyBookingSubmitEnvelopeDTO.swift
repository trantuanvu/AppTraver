//
//  CancelMyBookingSubmitEnvelopeDTO.swift
//  Eluxia
//
//  Created by admin on 4/12/25.
//

import Foundation

struct CancelMyBookingSubmitEnvelopeDTO: Decodable {
    let success: Bool
    let data: Bool?
    let currentTime: Int64?
    let traceId: String?
}
