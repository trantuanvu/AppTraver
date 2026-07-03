//
//  DateParser.swift
//  Eluxia
//
//  Created by admin on 8/1/26.
//

// DateParser.swift

// DateParser.swift
import Foundation



enum DateParser {

    static func parseFlightDate(_ raw: String) -> Date? {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")

        let formats = [
            "dd MMM yyyy",          // 🔥 FLIGHT DATE → LOCAL
            "dd/MM/yyyy",
            "yyyyMMdd",
            "yyyy-MM-dd",
            "yyyy-MM-dd'T'HH:mm:ss",
            "yyyy-MM-dd'T'HH:mm:ssZ",
            "yyyy-MM-dd'T'HH:mm:ss.SSSZ",
            "yyyy-MM-dd'T'HH:mm:ss.SSS"
        ]

        for format in formats {
            formatter.dateFormat = format

            // 🔥 QUAN TRỌNG
            if format == "dd MMM yyyy" {
                formatter.timeZone = TimeZone.current
            } else {
                formatter.timeZone = TimeZone(secondsFromGMT: 0)
            }

            if let date = formatter.date(from: raw) {
                return date
            }
        }

        return nil
    }
}

