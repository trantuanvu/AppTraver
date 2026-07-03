//
//  AuthDeviceSessionRequest.swift
//  Eluxia
//
//  Created by admin on 30/12/25.
//

import Foundation

struct AuthDeviceSessionRequest: Encodable {
    let challenge: String
    let deviceHash: String
    let timestampt: Int64
    let signature: String
}
