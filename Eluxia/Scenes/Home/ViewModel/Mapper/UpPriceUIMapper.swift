

import Foundation

enum UpPriceUIMapper {
    // Hàm ánh xạ từ UpPriceItemDTO sang TicketTypeModel
    static func mapList(_ dtos: [UpPriceItemDTO]) -> [TicketTypeModel] {
        return dtos.map { dto in
            let title = dto.cabinName ?? "Economy"
            let perPax = Double(dto.avgPrice) ?? 0
            let currency = dto.currency
            let total = Double(dto.totalPrice)
            let pax    = dto.totalPax
            
            // Format thông tin hành lý
            let cabinBag = formatCabinBaggage(dto.cabinBaggage?.value)
            let checkedBag = formatCheckedBaggage(dto.checkingBaggage?.value)
            
            let displayName = airlineDisplayName(dto.airlineItinerary?.airlineInfos) // 👈 dùng rule mới
            // Tách ngày giờ từ API
            let depDate = formatDateFromString(dto.departureDateTime)
            let depTime = formatTimeFromString(dto.departureDateTime)
            
            let arrDate = formatDateFromString(dto.arrivalDateTime)
            let arrTime = formatTimeFromString(dto.arrivalDateTime)
            
            let logoURL = sanitizeLogoURL(dto.airlineItinerary?.iconLink) ?? "defaultLogoURL" // Đặt URL mặc định khi không có logo hợp lệ
            var stopsText: String {
                if dto.stops == 0 { return "Direct" }
                if dto.stops == 1 { return "1 stop" }
                return "\(dto.stops) stops"
            }
            
            // Ánh xạ từ dto sang TicketTypeModel
            return TicketTypeModel(
                id: dto.id,
                title: displayName,
                pricePerPax: perPax,
                currency: currency,
                cabinBaggage: cabinBag,
                cabinName: dto.cabinName ?? "",
                checkedBaggage: checkedBag,
                reschedulable: dto.reschedulable,
                refundable: dto.refundable,
                flightId: nil,  // ID chuyến bay (nếu có từ API)
                iconLink: logoURL,  // Lấy logo của hãng hàng không
                departDateText: depDate, // Thời gian khởi hành
                departTimeText: depTime, // Giờ khởi hành
                arriveDateText: arrDate, // Thời gian đến
                arriveTimeText: arrTime, // Giờ đến
                departCity: dto.originAirport.cityName ?? "",
                departCode: dto.originAirport.airportCode,
                arriveCity: dto.destinationAirport.cityName ?? "",
                arriveCode: dto.destinationAirport.airportCode,
                stops: stopsText,
                stopDurationText: hm(dto.totalDuration ?? 0),
                avgPriceText: "\(perPax) \(currency)",  // Giá trung bình
                totalPrice: total,
                totalPax: pax  
            )
        }
    }

    // Helper methods to format baggage info
    private static func formatCabinBaggage(_ value: String?) -> String {
        guard let v = value?.trimmingCharacters(in: .whitespacesAndNewlines), !v.isEmpty else { return "—" }
        let up = v.uppercased()
        if up == "SB" { return "Small bag only" }
        if up.hasSuffix("KG") { return "1 x \(v.lowercased())/person" }
        return v
    }

    
    // Fix New: thêm SB + KG giống cabin, nhưng vẫn giữ 0PC / 1PC / 2PC
    private static func formatCheckedBaggage(_ value: String?) -> String {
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

    // Helper function for airline name
    private static func formatAirlineName(_ airlineInfos: [AirlineInfoDTO]?) -> String {
        guard let firstAirline = airlineInfos?.first else { return "Unknown Airline" }
        
        if airlineInfos?.count ?? 0 > 1 {
            return "\(firstAirline.name ?? "Unknown Airline") (Operated by \(firstAirline.airlineAgency ?? "Unknown"))"
        } else {
            return firstAirline.name ?? "Unknown Airline"
        }
    }

    // Helper functions to format date and time correctly from API response
    private static func formatDateFromString(_ dateTime: String) -> String {
        // Extract the date part (before 'T') and format as "dd MMM yyyy"
        let datePart = dateTime.split(separator: "T")[0]
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        if let date = formatter.date(from: String(datePart)) {
            formatter.dateFormat = "dd MMM yyyy" // "09 Nov 2025"
            return formatter.string(from: date)
        }
        return ""
    }

    private static func formatTimeFromString(_ dateTime: String) -> String {
        // Extract the time part (after 'T') and format as "HH:mm"
        let timePart = dateTime.split(separator: "T")[1]
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm:ss"
        if let time = formatter.date(from: String(timePart)) {
            formatter.dateFormat = "HH:mm" // "05:40"
            return formatter.string(from: time)
        }
        return ""
    }
    
    // Helper function to calculate duration in "hh:mm" format

    private static func hm(_ minutes: Int) -> String {
        let hours = minutes / 60
        let minutes = minutes % 60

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
    

    
    
    private static func airlineDisplayName(_ infos: [AirlineInfoDTO]?) -> String {
        guard let infos = infos, !infos.isEmpty else {
            return "Unknown Airline"
        }

        // 1) Gom tất cả tên hãng lại: "Philippine, Vietnam Air"
        let names: [String] = infos.compactMap { info in
            let name = (info.name ?? info.airlineAgency ?? "")
                .trimmingCharacters(in: .whitespacesAndNewlines)
            return name.isEmpty ? nil : name
        }

        let base: String = {
            if names.isEmpty {
                return "Unknown Airline"
            } else {
                return names.joined(separator: ", ")
            }
        }()

        // 2) Rule "Operated by" giống bên FlightUIMapper
        //    Dựa vào airlineInfos.first
        guard let first = infos.first else {
            return base
        }

        let code = (first.code ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        let agencyCode = (first.agencyCode ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        let agencyName = (first.airlineAgency ?? "").trimmingCharacters(in: .whitespacesAndNewlines)

        if !agencyName.isEmpty, !agencyCode.isEmpty, !code.isEmpty, code != agencyCode {
            return "\(base) (Operated by \(agencyName))"
        }

        return base
    }

}
