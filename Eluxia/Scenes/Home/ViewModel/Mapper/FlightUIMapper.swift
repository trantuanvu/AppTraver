
import Foundation

enum FlightUIMapper {

    /// Map từ SDFlight (SwiftData) -> FlightItem (UI)
    static func map(_ sd: SDFlight) -> FlightItem {

        
        let logo = sanitizeLogoURL(sd.itineraryIconLink)
                ?? sanitizeLogoURL(sd.airlineIconLink)   // fallback sang logo hãng
                ?? ""

        // Agency: chỉ hiện khi agencyCode khác airlineCode; bọc trong () luôn
        let agency: String = {
            // ✅ airlineCode là String (non-optional), KHÔNG if let
            guard let agencyCode = sd.airlineAgencyCode else { return "" }
            let airlineCode = sd.airlineCode
            let name = (sd.airlineAgency ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
            guard !name.isEmpty, agencyCode != airlineCode else { return "" }
            //return "(\(name))"
            return "\(name)"
        }()
        // 👇 Tạo displayName theo rule code vs agencyCode trên dữ liệu SDFlight
                let displayName: String = {
                    let base = sd.airlineName.trimmingCharacters(in: .whitespacesAndNewlines)
                    let code = sd.airlineCode.trimmingCharacters(in: .whitespacesAndNewlines)           // non-optional
                    let agencyCode = (sd.airlineAgencyCode ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
                    let agencyName = (sd.airlineAgency ?? "").trimmingCharacters(in: .whitespacesAndNewlines)

                    if !agencyName.isEmpty, !agencyCode.isEmpty, code != agencyCode {
                        return "\(base) (Operated by \(agencyName))"
                    }
                    return base
                }()

        // Date/Time formatting
        let depDate = formatDate(sd.depart)   // "dd MMM yyyy"
        let depTime = formatTime(sd.depart)   // "HH:mm"
        let arrDate = formatDate(sd.arrive)
        let arrTime = formatTime(sd.arrive)

        // Duration → stopDuration "01h 30m"
        let totalMins: Int = sd.totalDuration > 0
            ? sd.totalDuration
            : max(0, Int(sd.arrive.timeIntervalSince(sd.depart) / 60))
        
        let stopDurationText = formatHM(minutes: totalMins)

        // Avg price text (PriceUtils đã format ký hiệu tiền tệ)
        let avgPriceText: String = {
            if let avg = sd.avgPrice {
                return PriceUtils.formatPrice(currencyCode: sd.currency, amount: avg)
            } else {
                return PriceUtils.formatPrice(currencyCode: sd.currency, amount: sd.totalPrice)
            }
        }()

        
        return FlightItem(
            airlineLogo: logo,
            airlineName: displayName,
            airlineAgency: agency,                       // "" hoặc "(Agency)"
            cabinName: sd.cabinName ?? (sd.cabinType ?? ""),
            departureDate: depDate,
            departureTime: depTime,
            departureCity: sd.fromCity,
            departureCode: sd.fromCode,
            arrivalDate: arrDate,
            arrivalTime: arrTime,
            arrivalCity: sd.toCity,
            arrivalCode: sd.toCode,
            stops: sd.stops,
            stopDuration: stopDurationText,
            avgPrice:  sd.avgPrice ?? sd.totalPrice,
            totalPrice: sd.totalPrice,
            currency: sd.currency,
          //  ticketType: ticket,
            flightId: sd.id,
           // searchId: sd.searchId,
            searchId: sd.session?.searchId ?? "",
            itineraryType: ItineraryType(rawValue: (sd.itineraryType ?? "OUTBOUND")) ?? .outbound
        )
    }

    // MARK: - Helpers
 
    private static func sanitizeLogoURL(_ raw: String?) -> String? {
        guard var s = raw?.trimmingCharacters(in: .whitespacesAndNewlines),
              !s.isEmpty else { return nil }

        // 1) Fix JSON-escaped slash: "https:\/\/" -> "https://"
        if s.contains("\\/") {
            s = s.replacingOccurrences(of: "\\/", with: "/")
        }

        // 2) Chuẩn hóa scheme
        if s.hasPrefix("//") {
            s = "https:" + s
        } else if s.hasPrefix("http://") {
            s = s.replacingOccurrences(of: "http://", with: "https://")
        } else if !s.hasPrefix("https://") && !s.hasPrefix("http://") {
            // nếu BE trả thiếu scheme thì mình tự thêm https
            s = "https://" + s
        }

        return s
    }

    private static func formatDate(_ d: Date) -> String {
        let f = DateFormatter()
        f.locale = Locale(identifier: "en_US_POSIX")
        f.dateFormat = "dd MMM yyyy"
        return f.string(from: d)
    }

    private static func formatTime(_ d: Date) -> String {
        let f = DateFormatter()
        f.locale = Locale(identifier: "en_US_POSIX")
        f.dateFormat = "HH:mm"
        return f.string(from: d)
    }


    
    private static func formatHM(minutes totalMinutes: Int) -> String {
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

}

