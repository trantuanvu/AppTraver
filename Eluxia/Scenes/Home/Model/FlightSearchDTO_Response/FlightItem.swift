//
//  FlightItem.swift
//  Eluxia
//
//  Created by admin on 18/9/25.
//

import Foundation

struct FlightItem: Identifiable, Hashable {
   
    var id: String { flightId }
    let airlineLogo: String
    let airlineName: String
    let airlineAgency: String
    let cabinName: String

    // Original String fields (for existing UI)
    let departureDate: String
    let departureTime: String
    let departureCity: String
    let departureCode: String

    let arrivalDate: String
    let arrivalTime: String
    let arrivalCity: String
    let arrivalCode: String

    // 🔧 CHANGED: giữ Int cho stops
    var stops: Int

    let stopDuration: String
    
   // let avgPrice: String
    let avgPrice: Double?

    // New numeric price + currency
    let totalPrice: Double
    let currency: String
  //  let ticketType: TicketTypeModel
    let flightId: String   // ⬅️ NEW: id từ /flight/search (backend id)
    let searchId: String              // từ /flight/search (searchId gốc)
    let itineraryType: ItineraryType  // từ API: "OUTBOUND"/"INBOUND"

    // 🔧 ADDED: chuyển Int → text cho UI (giữ tương thích view cũ)
    var stopsText: String {
        if stops <= 0 { return "Direct" }
        if stops == 1 { return "1 stop" }
        return "\(stops) stops"
    }

    // Computed Date values
    var departureDateValue: Date { DateUtils.date(from: departureDate) }
    var arrivalDateValue: Date { DateUtils.date(from: arrivalDate) }

    
}

// MARK: 🔧 ADD - FlightItem+Mapper.swift
// FlightItem+Mapping.swift

import Foundation

// Nếu bạn đã có các formatter chung thì giữ nguyên, còn không thêm tạm:
private let uiDateFormatter: DateFormatter = {
    let f = DateFormatter()
    f.dateFormat = "d MMM yyyy"
    return f
}()

private let uiTimeFormatter: DateFormatter = {
    let f = DateFormatter()
    f.dateFormat = "HH:mm"
    return f
}()

private func makeAvgPriceText(_ price: Double, _ currency: String) -> String {
    // đơn giản hoá: 1,234,567 + currency
    let nf = NumberFormatter()
    nf.numberStyle = .decimal
    let p = nf.string(from: NSNumber(value: price)) ?? "\(price)"
    return "\(p) \(currency)"
}

private func formatHM(minutes: Int) -> String {
    let h = minutes / 60
    let m = minutes % 60
    if h > 0 && m > 0 { return "\(h)h \(m)m" }
    if h > 0 { return "\(h)h" }
    return "\(m)m"
}


extension FlightItem {
    static func fromSD(_ sd: SDFlight) -> FlightItem {
        // Logo: ưu tiên itineraryIconLink → airlineIconLink → rỗng (UI dùng SDWebImage sẽ hiện placeholder)
        let logo = sd.itineraryIconLink ?? sd.airlineIconLink ?? ""

        // Tên hãng: dùng trực tiếp từ local (backend đã map vào đây)
        let name = sd.airlineName

        // Agency: local hiện chưa lưu rule code != agencyCode → để trống (UI sẽ ẩn)
        let agency = ""

        // Cabin
        let cabin = sd.cabinName ?? "Economy"

        // Date/Time hiển thị (từ Date local)
        let depDate = Self.formatDate(sd.depart)   // "dd MMM yyyy"
        let depTime = Self.formatTime(sd.depart)   // "HH:mm"
        let arrDate = Self.formatDate(sd.arrive)
        let arrTime = Self.formatTime(sd.arrive)

        // Tổng thời lượng bay (hiển thị ở chỗ stopDuration của UI cũ)
        let totalMinutes = max(0, Int(sd.arrive.timeIntervalSince(sd.depart) / 60))
        let durationText = Self.formatHM(minutes: totalMinutes)

        // Giá hiển thị trung bình: nếu local chưa lưu avgPrice, dùng totalPrice để format theo currency
        let avgForDisplay = sd.totalPrice
        let avgText = PriceUtils.formatPrice(currencyCode: sd.currency, amount: avgForDisplay)

        return FlightItem(
            airlineLogo: logo,
            airlineName: name,
            airlineAgency: agency,
            cabinName: cabin,
            departureDate: depDate,
            departureTime: depTime,
            departureCity: sd.fromCity,
            departureCode: sd.fromCode,
            arrivalDate: arrDate,
            arrivalTime: arrTime,
            arrivalCity: sd.toCity,
            arrivalCode: sd.toCode,
            stops: sd.stops,                  // Int
            stopDuration: durationText,       // dùng tổng thời lượng bay
            avgPrice: sd.avgPrice ?? sd.totalPrice,               // "$xx.xx" hoặc "đx.xxx.xxx" theo PriceUtils
            totalPrice: sd.totalPrice,
            currency: sd.currency,
      //      ticketType: TicketTypeModel.placeholder(from: sd),
            flightId: sd.id ,
//            searchId: sd.searchId,
//            itineraryType: ItineraryType(rawValue: sd.itineraryType!)!
            searchId: sd.session?.searchId ?? "",                   // ✅ lấy từ session
            itineraryType: ItineraryType(rawValue: (sd.itineraryType ?? "OUTBOUND")) ?? .outbound // ✅ an toàn
            
        )
    }

    // MARK: - helpers
    private static func formatDate(_ date: Date) -> String {
        let df = DateFormatter()
        df.locale = Locale(identifier: "en_US_POSIX")
        df.dateFormat = "dd MMM yyyy"   // tháng 3 ký tự như yêu cầu
        return df.string(from: date)
    }

    private static func formatTime(_ date: Date) -> String {
        let tf = DateFormatter()
        tf.locale = Locale(identifier: "en_US_POSIX")
        tf.dateFormat = "HH:mm"
        return tf.string(from: date)
    }

//    private static func formatHM(minutes: Int) -> String {
//        let h = minutes / 60
//        let m = minutes % 60
//        if h > 0 && m > 0 { return "\(h)h \(m)m" }
//        if h > 0 { return "\(h)h" }
//        return "\(m)m"
//    }
    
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

extension FlightItem {
    /// Giá trung bình hiển thị cho UI, luôn có dấu phẩy ngàn và ký hiệu tiền tệ
    var avgPriceText: String {
        let priceValue = avgPrice ?? totalPrice
        return PriceUtils.formatPrice(currencyCode: currency, amount: priceValue)
    }
}
