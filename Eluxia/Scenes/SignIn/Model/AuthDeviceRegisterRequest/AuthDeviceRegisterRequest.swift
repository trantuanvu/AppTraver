//
//  AuthDeviceRegisterRequest.swift
//  Eluxia
//
//  Created by admin on 17/12/25.
//

import Foundation

struct AuthDeviceRegisterRequest: Encodable {
    let deviceId: String
    let deviceType: String
    let publicKey: String
    let signature: String
    let os: String
    let osVersion: String
    let userAgent: String
}
