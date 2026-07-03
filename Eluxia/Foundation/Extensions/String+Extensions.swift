//
//  String+Extensions.swift
//  Eluxia
//
//  Created by admin on 13/10/25.
//

import Foundation
extension String {
    /// Bỏ escape "\/" và trim khoảng trắng
    var _fr_trimAndUnescape: String {
        self.replacingOccurrences(of: "\\/", with: "/")
            .trimmingCharacters(in: .whitespacesAndNewlines)
    }

    /// Chuẩn hoá và trả về URL nếu hợp lệ (hỗ trợ "Https://", "http://", "https://", "www.")
    var _fr_normalizedURL: URL? {
        let s = self._fr_trimAndUnescape
        let lower = s.lowercased()
        let withScheme: String
        if lower.hasPrefix("http://") || lower.hasPrefix("https://") {
            withScheme = s
        } else if lower.hasPrefix("www.") {
            withScheme = "https://" + s
        } else {
            return nil
        }
        return URL(string: withScheme)
    }
}
