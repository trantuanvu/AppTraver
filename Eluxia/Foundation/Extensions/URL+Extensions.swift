//
//  URL+Extensions.swift
//  Eluxia
//
//  Created by admin on 30/11/25.
//

import Foundation


extension URL {
    // Extension to extract query parameters from URL
    var queryParameters: [String: String]? {
        guard let components = URLComponents(url: self, resolvingAgainstBaseURL: false),
              let queryItems = components.queryItems else {
            return nil
        }

        var params = [String: String]()
        for item in queryItems {
            params[item.name] = item.value
        }
        return params
    }
}

