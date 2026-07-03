//
//  SignInWithPasswordResponse.swift
//  Eluxia
//
//  Created by admin on 23/12/25.
//



// SignInWithPasswordResponse.swift
import Foundation

struct SignInWithPasswordResponseData: Codable {
    let accessToken: String
    let tokenType: String
    let expiresIn: Int
    let userId: String
    let userName: String
    let userEmail: String
}

struct SignInWithPasswordResponse: Codable {
    let data: SignInWithPasswordResponseData?
    let code: String
    let message: String?
    let localizedMessage: String?
    let currentTime: Int64
    let traceId: String
    let success: Bool
}
