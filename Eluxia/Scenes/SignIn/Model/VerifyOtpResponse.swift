//
//  VerifyOtpResponse.swift
//  Eluxia
//
//  Created by admin on 21/8/25.
//

import Foundation

struct VerifyOtpResponse: Decodable {
    let isSuccess: Bool
    let code: String?
    let message: String?
    let localizedMessage: String?
    let data: Bool?
    let errors: [APIError]?

    struct APIError: Decodable {
        let code: String?
        let message: String?
        let localizedMessage: String?
    }

    private enum CodingKeys: String, CodingKey {
        case isSuccess, success, code, message, localizedMessage, data, errors
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)

        self.isSuccess = (try? c.decodeIfPresent(Bool.self, forKey: .success)) ??
                          (try? c.decodeIfPresent(Bool.self, forKey: .isSuccess)) ??
                          false

        self.code = try? c.decodeIfPresent(String.self, forKey: .code)
        self.message = try? c.decodeIfPresent(String.self, forKey: .message)
        self.localizedMessage = try? c.decodeIfPresent(String.self, forKey: .localizedMessage)
        self.data = try? c.decodeIfPresent(Bool.self, forKey: .data)
        self.errors = try? c.decodeIfPresent([APIError].self, forKey: .errors)
    }

    // Prioritize errors[0].localizedMessage, then fallback to other messages
    var displayMessage: String {
        if let s = errors?.first?.localizedMessage, !s.isEmpty { return s }
        if let s = localizedMessage, !s.isEmpty { return s }
        if let s = message, !s.isEmpty { return s }
        if let s = code, !s.isEmpty { return s }
        return "Verification failed"
    }
}
