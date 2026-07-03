



import Foundation

// MARK: - Trip kind (đúng schema backend)
enum TripKind: String { case oneWay = "OneWay", returnTrip = "Return" }

struct FlightSearchRequestBuilder {

    // MARK: - Calendars & Formatters (LOCAL, không UTC)
    private static var localCal: Calendar = {
        var c = Calendar(identifier: .gregorian)
        c.timeZone = .current
        return c
    }()

    /// Formatter xuất "yyyy-MM-dd'T'HH:mm:ss" (KHÔNG timezone/không Z)
    private static var wallClockFormatter: DateFormatter = {
        let f = DateFormatter()
        f.calendar = localCal
        f.timeZone = .current
        f.locale = Locale(identifier: "en_US_POSIX")
        f.dateFormat = "yyyy-MM-dd'T'HH:mm:ss"
        return f
    }()

    // MARK: - Helpers (LOCAL)

    /// Chuẩn hoá một Date về độ chính xác giây (bỏ nanosecond) theo LOCAL.
    private static func stripToSecond(_ d: Date) -> Date {
        let comps = localCal.dateComponents([.year, .month, .day, .hour, .minute, .second], from: d)
        return localCal.date(from: comps) ?? d
    }

    /// Ghép Y-M-D của ngày chọn với H-M-S (từ nowCaptured) để tạo wall-clock LOCAL.
    private static func localWallClockOnPickedDayString(_ pickedLocalDate: Date,
                                                       nowCaptured: Date) -> String {
        let ymd = localCal.dateComponents([.year, .month, .day], from: pickedLocalDate)
        let hms = localCal.dateComponents([.hour, .minute, .second], from: nowCaptured)

        var comps = DateComponents()
        comps.calendar = localCal
        comps.timeZone = .current
        comps.year = ymd.year
        comps.month = ymd.month
        comps.day = ymd.day
        comps.hour = hms.hour
        comps.minute = hms.minute
        comps.second = hms.second

        let d = localCal.date(from: comps) ?? nowCaptured
        return wallClockFormatter.string(from: d)
    }

    /// Tạo chuỗi "yyyy-MM-dd'T'00:00:00" LOCAL cho ngày chọn.
    private static func localMidnightString(_ pickedLocalDate: Date) -> String {
        let start = localCal.startOfDay(for: pickedLocalDate)
        return wallClockFormatter.string(from: start)
    }

    /// Nếu là hôm nay → H:M:S của nowCaptured; nếu không → 00:00:00 (LOCAL)
    private static func wallClockStringForSending(_ pickedLocalDate: Date,
                                                  nowCaptured: Date) -> String {
        if localCal.isDateInToday(pickedLocalDate) {
            return localWallClockOnPickedDayString(pickedLocalDate, nowCaptured: nowCaptured)
        } else {
            return localMidnightString(pickedLocalDate)
        }
    }

    // MARK: - Build request (KHÔNG cộng +3h/+6h, KHÔNG UTC)
    static func build(from home: HomeViewModel, clientId: String = "ios") throws -> SearchFlightRequest {
        // Chụp NOW một lần & strip tới giây để tránh lệch so với clock hiển thị
        let nowRaw = Date()
        let now = stripToSecond(nowRaw)

        // 1) Segment đầu tiên
        guard let seg = home.flights.first else {
            throw APIError.custom("Missing origin/destination")
        }

        // 2) Validate cơ bản
        if let msg = home.searchValidationMessage() {
            throw APIError.custom(msg)
        }

        // 3) Determine trip
        let trip: TripKind = (home.tripType == .oneWay) ? .oneWay : .returnTrip

        // 4) Validate theo NGÀY (LOCAL)
        let todayStart = localCal.startOfDay(for: now)

        // depart không quá khứ
        if localCal.startOfDay(for: home.departDate) < todayStart {
            throw APIError.custom("Departure date must not be in the past.")
        }

        var inboundDate: Date? = nil
        if trip == .returnTrip {
            guard let r = home.returnDate else {
                throw APIError.custom("Return date required for RoundTrip.")
            }
            if localCal.startOfDay(for: r) < todayStart {
                throw APIError.custom("Return date must not be in the past.")
            }
            if localCal.startOfDay(for: r) < localCal.startOfDay(for: home.departDate) {
                throw APIError.custom("Return date must not be earlier than departure date.")
            }
            inboundDate = r
        }

        // 5) Chuẩn hóa **chuỗi** thời gian gửi lên (LOCAL wall-clock, không Z)
        let outboundString = wallClockStringForSending(home.departDate, nowCaptured: now)
        let inboundString  = inboundDate.map { wallClockStringForSending($0, nowCaptured: now) }

        // 6) Map theo schema backend
        let journey = Journey(
            departureDateTime: outboundString,
            originAirportCode: seg.fromCode,
            destinationAirportCode: seg.toCode,
            arrivalDateTime: inboundString        // nil nếu OneWay
        )

        let pax = PassengerInfo(
            adult: home.adults,
            child: home.children,
            infant: home.infants
        )

        let req = SearchFlightRequest(
                    journey: journey,
                    passengerInfo: pax,
                    cabinClass: home.cabinClassCode,     // <<< THÊM DÒNG NÀY
                    airTripType: trip.rawValue,
                    isDirectFlight: home.directFlightsOnly,
                    clientId: clientId
                )

        // 7) Debug log (in kèm now để đối chiếu)
        if let raw = try? String(data: JSONEncoder().encode(req), encoding: .utf8) {
            let nowStr = wallClockFormatter.string(from: now)
            print("🔎 NOW(local, sec)   = \(nowStr)")
            print("🔎 SearchFlightRequest (LOCAL wall-clock) =>\n\(raw)")
        }

        return req
    }
}
