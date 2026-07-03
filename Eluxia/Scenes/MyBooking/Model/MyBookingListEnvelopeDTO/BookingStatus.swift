
import Foundation
import SwiftUI

// MARK: - BookingStatus từ BE

public enum BookingStatus: String, Decodable,Equatable {
    case processing = "PROCESSING"
    case canceled   = "CANCELED"    // US spelling
    case cancelled  = "CANCELLED"   // UK spelling (BE có thể trả cái này)
    case draft      = "DRAFT"
    case booked     = "BOOKED"
    case confirm    = "CONFIRMED"
    case completed  = "COMPLETED"
    case pending    = "PENDING"
    case expired    = "EXPIRED"
    case failed     = "FAILED"
    case paid       = "PAID"
    case cancelling = "CANCELLING"
    case unknown

    public init(from decoder: Decoder) throws {
        let raw = try decoder.singleValueContainer().decode(String.self)
        self = BookingStatus(rawValue: raw.uppercased()) ?? .unknown
    }
}

// MARK: - PaymentStatus từ BE

/// Trạng thái thanh toán booking
public enum PaymentStatus: String, Decodable {
    case unpaid    = "UNPAID"
    case processing = "PROCESSING"
    case pending   = "PENDING"
    case paid      = "PAID"
    case expired   = "EXPIRED"
    case failed    = "FAILED"
    case canceled  = "CANCELED"
    case refunding = "REFUNDING"
    case refunded  = "REFUNDED"
    case unknown

    public init(from decoder: Decoder) throws {
        let raw = try decoder.singleValueContainer().decode(String.self)
        self = PaymentStatus(rawValue: raw.uppercased()) ?? .unknown
    }
}

// MARK: - UI Helpers cho BookingStatus

public extension BookingStatus {
    /// Text hiển thị cho segment + chip status
    var uiTitle: String {
        switch self {
        case .processing: return "Processing"
        case .booked:     return "Booked"
        case .confirm:    return "Confirmed"
        case .completed:  return "Completed"
        case .pending:    return "Pending"
        case .draft:      return "Draft"
        case .paid:       return "Paid"
        case .expired:    return "Expired"
        case .failed:     return "Failed"
        case .cancelling: return "Cancelling"
        case .canceled,
             .cancelled:  return "Cancelled"
        case .unknown:    return "-"
        }
    }

    /// Màu ở dạng hex, dùng cho ViewModel / mapper
    var badgeColorHex: String {
        switch self {
        case .processing, .pending:         return "#FBBF24"  // amber
        case .booked:                       return "#3B82F6"  // blue
        case .confirm:                      return "#22C55E"  // green
        case .completed, .paid:            return "#14B8A6"  // teal
        case .draft:                        return "#9CA3AF"  // gray
        case .expired:                      return "#DC2626"  // dark gray
        case .failed:                       return "#EF4444"  // strong red
        case .cancelling:                   return "#F59E0B"  // orange
        case .canceled, .cancelled:         return "#EF4444"  // red
        case .unknown:                      return "#9CA3AF"
        }
    }

    /// Color tiện cho View
    var chipColor: Color {
        Color(hex: badgeColorHex)
    }
}

// MARK: - UI Helpers cho PaymentStatus

public extension PaymentStatus {
    /// Text hiển thị ở góc phải: Paid / Unpaid / ...
    var uiTitle: String {
        switch self {
        case .unpaid:     return "Unpaid"
        case .processing: return "Processing"
        case .pending:    return "Pending"
        case .paid:       return "Paid"
        case .expired:    return "Expired"
        case .failed:     return "Failed"
        case .canceled:   return "Canceled"
        case .refunding:  return "Refunding"
        case .refunded:   return "Refunded"
        case .unknown:    return "-"
        }
    }

    /// Màu ở dạng hex cho payment badge
    var uiColorHex: String {
        switch self {
        case .unpaid:     return "#D97706" // amber
        case .processing: return "#FBBF24" // blue
        case .pending:    return "#FBBF24" // yellow/amber
        case .paid:       return "#16A34A" // green
        case .expired:    return "#DC2626" //  red
        case .failed:     return "#DC2626" // red
        case .canceled:   return "#EF4444" // red
        case .refunding:  return "#F59E0B" // orange
        case .refunded:   return "#6B7280" // gray
        case .unknown:    return "#9CA3AF" // neutral gray
        }
    }

    /// Color tiện cho View
    var badgeColor: Color {
        Color(hex: uiColorHex)
    }
}
