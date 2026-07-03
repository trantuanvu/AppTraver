//
//  CustomerModel.swift
//  Eluxia
//
//  Created by admin on 19/8/25.
//

import Foundation

struct CustomerModel: Codable {
  //  var id: UUID = .init()
    var accessToken : String
    var refreshToken: String
    var customer: CustomerInfoModel
    
}
