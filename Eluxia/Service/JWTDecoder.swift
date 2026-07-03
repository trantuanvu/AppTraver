//
//  JWTDecoder.swift
//  Eluxia
//
//  Created by admin on 30/12/25.
//

import Foundation



enum JWTDecoder {

    static func decodePayload(token: String) -> [String: Any]? {
        let segments = token.split(separator: ".")
        guard segments.count >= 2 else { return nil }

        let payloadSegment = String(segments[1])
        let padded = padBase64(payloadSegment)

        guard let data = Data(base64Encoded: padded) else { return nil }

        return try? JSONSerialization.jsonObject(
            with: data,
            options: []
        ) as? [String: Any]
    }

    private static func padBase64(_ base64: String) -> String {
        let remainder = base64.count % 4
        if remainder == 0 { return base64 }
        return base64 + String(repeating: "=", count: 4 - remainder)
    }
}
