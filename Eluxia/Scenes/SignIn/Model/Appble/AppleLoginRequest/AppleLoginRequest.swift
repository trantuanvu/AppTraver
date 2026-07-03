//
//  AppleLoginRequest.swift
//  Eluxia
//
//  Created by admin on 25/5/26.
//


import Foundation

struct AppleLoginRequest: Codable {

    let authorizationCode: String
    let identityToken: String
    let email: String
    let firstName: String
    let lastName: String
}
