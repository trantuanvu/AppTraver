//
//  CommonAPIErrorDetails.swift
//  Eluxia
//
//  Created by admin on 13/11/25.
//

import Foundation



public struct CommonAPIErrorDetails: Decodable {
    public let code: String?
    public let message: String?
    public let localizedMessage: String?
    public let field: String?
}
