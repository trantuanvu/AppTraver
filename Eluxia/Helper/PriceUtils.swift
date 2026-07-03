//
//  PriceUtils.swift
//  Eluxia
//
//  Created by admin on 22/9/25.
//

import Foundation

/// Helper cho format giá tiền & passenger type
struct PriceUtils {
    

    /// Format giá tiền kèm ký hiệu tiền tệ, ví dụ: $2,780.82 hoặc đ1,234,567
//        static func formatPrice(currencyCode: String, amount: Double) -> String {
//            let symbol = symbol(for: currencyCode)
//
//            let formatter = NumberFormatter()
//            formatter.locale = Locale(identifier: "en_US_POSIX")
//            formatter.numberStyle = .decimal
//            formatter.groupingSeparator = ","        // dấu phẩy cho hàng nghìn
//            formatter.decimalSeparator = "."         // dấu chấm cho thập phân
//
//            // VND hiển thị 0 chữ số, các loại khác hiển thị 2 chữ số
//            let fractionDigits = (currencyCode.uppercased() == "VND") ? 0 : 2
//            formatter.minimumFractionDigits = fractionDigits
//            formatter.maximumFractionDigits = fractionDigits
//
//            let number = formatter.string(from: NSNumber(value: amount)) ?? String(format: "%.\(fractionDigits)f", amount)
//
//            return symbol.isEmpty ? number : "\(symbol)\(number)"
//        }

    
    static func formatPrice(currencyCode: String, amount: Double) -> String {
           let symbol = symbol(for: currencyCode)

           let formatter = NumberFormatter()
           formatter.numberStyle = .decimal
           formatter.groupingSeparator = ","
           formatter.decimalSeparator = "."
           formatter.minimumFractionDigits = (currencyCode.uppercased() == "VND") ? 0 : 2
           formatter.maximumFractionDigits = (currencyCode.uppercased() == "VND") ? 0 : 2

           let number = formatter.string(from: NSNumber(value: amount)) ?? String(format: "%.2f", amount)

           return symbol.isEmpty ? number : "\(symbol)\(number)"
       }
    
    
    /// Format giá tiền kèm "/pax"
    static func formatPricePerPax(currencyCode: String, amount: Double) -> String {
        return "\(formatPrice(currencyCode: currencyCode, amount: amount))/pax"
    }
    
    /// Format tổng giá cho nhiều hành khách
    static func formatTotalForPaxes(currencyCode: String, amount: Double, paxCount: Int) -> String {
        let formatted = formatPrice(currencyCode: currencyCode, amount: amount)
        let paxWord = paxCount > 1 ? "paxes" : "pax"
        return "\(formatted) for \(paxCount) \(paxWord)"
    }
    
    /// Map passenger type code từ API sang text hiển thị
    static func passengerTypeText_(_ code: String) -> String {
        switch code.uppercased() {
        case "ADT": return "Adult"
        case "CHD": return "Child"
        case "INF": return "Infant"
        default: return code
        }
    }
    
    private static func baseNumberFormatter(fractionDigits: Int) -> NumberFormatter {
        let nf = NumberFormatter()
        nf.locale = Locale(identifier: "en_US_POSIX")
        nf.numberStyle = .decimal
        nf.groupingSeparator = ","
        nf.decimalSeparator = "."
        nf.minimumFractionDigits = fractionDigits
        nf.maximumFractionDigits = fractionDigits
        return nf
    }
    
}


extension PriceUtils {
    /// Map "ADT"/"CHD"/"INF" → "Adult"/"Child"/"Infant"
    static func passengerTypeText(_ code: String) -> String {
        PassengerCode(rawValue: code.uppercased())?.displayName ?? code
    }

    /// Strict 2-decimal currency formatter using currency code (e.g., "USD")

    
    static func format2(currencyCode: String, amount: Double) -> String {
        formatPrice(currencyCode: currencyCode, amount: amount)
    }

}

private extension Double {
    func roundToCents() -> Double {
        (self * 100).rounded() / 100
    }
}



extension PriceUtils {
    /// Map currency code -> symbol mong muốn
    static func symbol(for code: String) -> String {
        switch code.uppercased() {
        case "USD": return "$"
        case "VND": return "đ"
        case "EUR": return "€"
        case "GBP": return "£"
        case "JPY": return "¥"
        default:    return ""  // fallback: không thêm code
        }
    }

    /// Format số với dấu phẩy ngàn, cố định 2 chữ số (USD, EUR, …) / 0 chữ số (VND)

    
    static func formatAmount(_ amount: Double, fractionDigits: Int) -> String {
        let nf = baseNumberFormatter(fractionDigits: fractionDigits)
        return nf.string(from: NSNumber(value: amount))
            ?? String(format: "%.\(fractionDigits)f", amount)
    }

    /// Format “$12.34” hoặc “đ1,234”

    
    static func formatSymbolOnly(currencyCode: String, amount: Double) -> String {
        let sym = symbol(for: currencyCode)
        let number = formatAmount(amount, fractionDigits: 2)
        return sym.isEmpty ? number : "\(sym)\(number)"
    }

}
