//
//  DateUtils.swift
//  Eluxia
//
//  Created by admin on 24/9/25.
//

import Foundation



struct DateUtils {
    /// Chuyển từ String (ví dụ "23 Sep 2025") sang Date
    static func date(from string: String, format: String = "dd MMM yyyy") -> Date {
        let formatter = DateFormatter()
        formatter.dateFormat = format
        formatter.locale = Locale(identifier: "en_US_POSIX") // đảm bảo parse tháng tiếng Anh
        return formatter.date(from: string) ?? Date()
    }
    
    /// Chuyển từ Date sang String theo format
    static func string(from date: Date, format: String = "dd MMM yyyy") -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = format
        formatter.locale = Locale(identifier: "en_US_POSIX")
        return formatter.string(from: date)
    }
}
