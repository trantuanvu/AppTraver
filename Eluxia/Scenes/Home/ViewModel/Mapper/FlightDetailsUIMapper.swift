

import Foundation

enum FlightDetailsUIMapper {

    static func map(_ dto: FlightDetailDTO) -> FlightItemTabDetail {
        // ===== 1. Dùng chuỗi ISO gốc để tách ngày / giờ cho UI =====
        // Ví dụ "2025-11-29T09:40:00+07:00"
        let depDateText = formatDisplayDate(fromISO: dto.departureTime)  // "29 Nov 2025"
        let depTimeText = formatDisplayTime(fromISO: dto.departureTime)  // "09:40"

        let arrDateText = formatDisplayDate(fromISO: dto.arrivalTime)
        let arrTimeText = formatDisplayTime(fromISO: dto.arrivalTime)

        // ===== 2. Dùng Date để tính duration / layover như cũ =====
        let dep = parseISO(dto.departureTime)
        let arr = parseISO(dto.arrivalTime)

        let mins = dto.duration ?? max(0, Int(arr.timeIntervalSince(dep) / 60))
        let durationText = formatHM(minutes: mins)

        let cabin   = formatCabinBaggage(dto.cabinBaggage?.value)
        let checked = formatCheckedBaggage(dto.checkingBaggage?.value)

        // Layover text (giữ đúng logic cũ)
        let layoverInfo: String? = {
            guard let lv = dto.layover, lv > 0 else { return nil }
            let lvText = formatHM(minutes: lv)
            let aptName = dto.destinationAirport.airportName
            let aptCode = dto.destinationAirport.airportCode
            return "\(lvText) layover • \(aptName) (\(aptCode))"
        }()

        // Logo: ưu tiên airlineItinerary.iconLink → airlineInfos[0].iconLink → dto.iconLink
        let logoURL = dto.iconLink ?? ""

        return FlightItemTabDetail(
            departureTime: depTimeText,          // 👈 giờ (HH:mm)
            departureDate: depDateText,          // 👈 ngày (dd MMM yyyy)
            departureCity: dto.originAirport.cityName,
            departureCode: dto.originAirport.airportCode,
            departureAirport: dto.originAirport.airportName,
            duration: durationText,
            airlineLogo: logoURL,
            airlineName: dto.airlineName,
            cabinClass: dto.cabinName ?? "Economy",
            flightNumber: buildFlightNumber(
                mkt: dto.marketingCarrierCode,
                num: dto.marketingFlightNumber,
                fallback: dto.flightNumber
            ),
            equipment: dto.equipment ?? "",
            cabinBaggage: cabin,
            checkedBaggage: checked,
            arrivalTime: arrTimeText,            // 👈 giờ (HH:mm)
            arrivalDate: arrDateText,            // 👈 ngày (dd MMM yyyy)
            arrivalCity: dto.destinationAirport.cityName,
            arrivalCode: dto.destinationAirport.airportCode,
            arrivalAirport: dto.destinationAirport.airportName,
            layoverInfo: layoverInfo
        )
    }

    // MARK: - Date/time UI từ chuỗi ISO "2025-11-29T09:40:00+07:00"

    /// Cắt trước & sau 'T', loại bỏ timezone, trả về (yyyy-MM-dd, HH:mm:ss?)
    private static func splitISODateTime(_ s: String) -> (String, String) {
        let trimmed = s.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return ("", "") }

        let parts = trimmed.split(separator: "T", maxSplits: 1)
        let datePart = parts.first.map(String.init) ?? ""

        guard parts.count == 2 else { return (datePart, "") }
        var timePart = String(parts[1])

        // Cắt bỏ phần timezone: +07:00, -03:00, Z,...
        if let idx = timePart.firstIndex(where: { $0 == "+" || $0 == "-" || $0 == "Z" }) {
            timePart = String(timePart[..<idx])
        }

        return (datePart, timePart)
    }

    /// "2025-11-29T09:40:00" → "29 Nov 2025"
    public static func formatDisplayDate(fromISO iso: String) -> String {
        let (datePart, _) = splitISODateTime(iso)
        guard !datePart.isEmpty else { return "" }

        let inFmt = DateFormatter()
        inFmt.calendar = Calendar(identifier: .gregorian)
        inFmt.locale   = Locale(identifier: "en_US_POSIX")
        inFmt.timeZone = TimeZone(secondsFromGMT: 0)
        inFmt.dateFormat = "yyyy-MM-dd"

        guard let d = inFmt.date(from: datePart) else {
            // Nếu parse fail thì trả lại raw yyyy-MM-dd cho đỡ trống
            return datePart
        }

        let outFmt = DateFormatter()
        outFmt.calendar = Calendar(identifier: .gregorian)
        outFmt.locale   = Locale(identifier: "en_US_POSIX") // Tháng 3 chữ Anh
        outFmt.timeZone = TimeZone.current
        outFmt.dateFormat = "dd MMM yyyy"
        return outFmt.string(from: d)
    }

    /// "2025-11-29T09:40:00" → "09:40"
    public static func formatDisplayTime(fromISO iso: String) -> String {
        let (_, timePartRaw) = splitISODateTime(iso)
        guard !timePartRaw.isEmpty else { return "" }

        // timePartRaw có thể "09:40:00" → cắt 5 ký tự đầu
        let trimmed = timePartRaw.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.count >= 5 {
            let idx = trimmed.index(trimmed.startIndex, offsetBy: 5)
            return String(trimmed[..<idx]) // "HH:mm"
        }
        return trimmed
    }

 

    // MARK: - Date/Time helpers cho logic (duration, layover)

    public static func parseISO(_ s: String) -> Date {
        // 1) ISO8601 cơ bản
        let iso = ISO8601DateFormatter()
        iso.formatOptions = [
            .withFullDate, .withTime, .withColonSeparatorInTime
        ]
        if let d = iso.date(from: s) { return d }

        // 2) "yyyy-MM-dd'T'HH:mm:ss"
        let f1 = DateFormatter()
        f1.calendar = Calendar(identifier: .gregorian)
        f1.locale   = Locale(identifier: "en_US_POSIX")
        f1.timeZone = TimeZone(secondsFromGMT: 0)
        f1.dateFormat = "yyyy-MM-dd'T'HH:mm:ss"
        if let d = f1.date(from: s) { return d }

        // 3) "yyyy-MM-dd'T'HH:mm:ssXXXXX" (có timezone)
        let f2 = DateFormatter()
        f2.calendar = Calendar(identifier: .gregorian)
        f2.locale   = Locale(identifier: "en_US_POSIX")
        f2.timeZone = TimeZone(secondsFromGMT: 0)
        f2.dateFormat = "yyyy-MM-dd'T'HH:mm:ssXXXXX"
        return f2.date(from: s) ?? Date()
    }
    

    public static func formatHM(minutes totalMinutes: Int) -> String {
        let hours = totalMinutes / 60
        let minutes = totalMinutes % 60

        // Case 1: Có giờ + có phút
        if hours > 0 && minutes > 0 {
            return "\(hours)h \(String(format: "%02d", minutes))m"
        }

        // Case 2: Chỉ có giờ (không hiển thị 00m)
        if hours > 0 {
            return "\(hours)h"
        }

        // Case 3: Chỉ có phút (< 1 giờ)
        return "\(minutes)m"
    }

    

    private static func sanitizeURL(_ s: String) -> String {
        let trimmed = s.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return "" }
        if trimmed.hasPrefix("//")      { return "https:" + trimmed }
        if trimmed.hasPrefix("http://") { return trimmed.replacingOccurrences(of: "http://", with: "https://") }
        return trimmed
    }

    private static func buildFlightNumber(mkt: String?, num: String?, fallback: String?) -> String {
        if let m = mkt, let n = num, !m.isEmpty, !n.isEmpty { return "\(m) \(n)" }
        return fallback ?? ""
    }

    // MARK: - Baggage

    public static func formatCabinBaggage(_ value: String?) -> String {
        guard let v = value?.trimmingCharacters(in: .whitespacesAndNewlines),
              !v.isEmpty else { return "" }
        let up = v.uppercased()
        if up == "SB" { return "Small bag only" }
        if up.hasSuffix("KG") { return "1 x \(v.lowercased())/person" }
        return v
    }


    
    // Fix New: thêm SB + KG giống cabin, nhưng vẫn giữ 0PC / 1PC / 2PC
    public static func formatCheckedBaggage(_ value: String?) -> String {
        guard let v = value?.trimmingCharacters(in: .whitespacesAndNewlines),
              !v.isEmpty else { return "—" }
        let up = v.uppercased()
        
        // Fix New: hỗ trợ SB + KG cho checked baggage
        if up == "SB" { return "Small bag only" }
        if up.hasSuffix("KG") { return "1 x \(v.lowercased())/person" }
        
        switch up {
        case "0PC": return "Not included"
        case "1PC": return "1 bag included"
        case "2PC": return "2 bags included"
        default:
            return v
        }
    }
    
}
