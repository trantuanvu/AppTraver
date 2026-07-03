


// MyBookingsFilter.swift

import Foundation

public struct MyBookingsFilter {
    public var status: BookingStatus?   // nil = All
    public var fromDate: Date?
    public var toDate: Date?
    public var keyword: String?

    public var page: Int        // 0-based
    public var pageSize: Int    // 20, 30,...

    public init(
        status: BookingStatus? = nil,
        fromDate: Date? = nil,
        toDate: Date? = nil,
        keyword: String? = nil,
        page: Int = 0,
        pageSize: Int = 20
    ) {
        self.status = status
        self.fromDate = fromDate
        self.toDate = toDate
        self.keyword = keyword
        self.page = page
        self.pageSize = pageSize
    }

    public func toQueryItems() -> [URLQueryItem] {
        var items: [URLQueryItem] = []

        if let status {
            items.append(URLQueryItem(name: "status", value: status.rawValue))
        }

        let df = DateFormatter()
        df.locale = Locale(identifier: "en_US_POSIX")
        df.timeZone = TimeZone(secondsFromGMT: 0)
        df.dateFormat = "yyyy-MM-dd"    // tuỳ BE yêu cầu, cần thì đổi sang ISO8601

        if let fromDate {
            items.append(URLQueryItem(name: "fromDate", value: df.string(from: fromDate)))
        }

        if let toDate {
            items.append(URLQueryItem(name: "toDate", value: df.string(from: toDate)))
        }

        if let keyword, !keyword.trimmingCharacters(in: .whitespaces).isEmpty {
            items.append(URLQueryItem(name: "keyword", value: keyword))
        }

        items.append(URLQueryItem(name: "page", value: String(page)))
        items.append(URLQueryItem(name: "pageSize", value: String(pageSize)))

        return items
    }
}
