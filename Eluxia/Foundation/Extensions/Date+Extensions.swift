//
//  Date+Extensions.swift
//  Eluxia
//
//  Created by admin on 9/10/25.
//

import Foundation



extension Date {
    /// "yyyy-MM-dd'T'HH:mm:ss" (local time, không kèm timezone)
    func toAPILocalString() -> String {
        let df = DateFormatter()
        df.calendar = Calendar(identifier: .gregorian)
        df.locale = Locale(identifier: "en_US_POSIX")
        df.timeZone = .current
        df.dateFormat = "yyyy-MM-dd'T'HH:mm:ss"
        return df.string(from: self)
    }
}




extension Date {

    func normalizedDOBDate() -> Date {

        var cal = Calendar(identifier: .gregorian)

        cal.timeZone = TimeZone(secondsFromGMT: 0)!

        let comps = cal.dateComponents(
            [.year, .month, .day],
            from: self
        )

        return cal.date(from: comps)!
    }
}
