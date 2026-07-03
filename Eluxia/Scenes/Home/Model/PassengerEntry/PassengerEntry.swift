//
//  PassengerEntry.swift
//  Eluxia
//
//  Created by admin on 30/10/25.
//
import Foundation

// MARK: - Slot + Entry cho từng hành khách
enum PassengerSlot: Hashable, Codable {
    case adult(Int)
    case child(Int)
    case infant(Int)

    var displayLabel: String {
        switch self {
        case .adult(let i):  return "Adult \(i)"
        case .child(let i):  return "Child \(i)"
        case .infant(let i): return "Infant \(i)"
        }
    }
}

struct PassengerEntry: Identifiable, Codable, Hashable {
    var id: String { slotKey }
    let slot: PassengerSlot
    let slotKey: String      // ví dụ: "adult_1"

    // Các field lưu từ form
    var title: String
    var firstName: String
    var lastName: String
    var dob: String          // dd/MM/yyyy
    var nationality: String
    var nationalityCode: String?
    var idOrPassport: String
    var passportNumber: String
    var countryOfIssue: String
    var countryOfIssueCode: String?
    var expiryDate: String   // dd/MM/yyyy

    // Hiển thị tên FULL UPPERCASE: “DO NGOC MINH TAM”
   
    var passportIssueCountryCode: String?// vd: "VN"
    var fullNameUppercased: String {
        let pieces = [firstName,lastName].joined(separator: " ").trimmingCharacters(in: .whitespaces)
        return pieces.uppercased()
    }
}


// PassengerEntry.swift  // PATCH (thêm helpers)
extension PassengerEntry {
    /// Set quốc tịch từ Country (đồng bộ name + code)
    mutating func applyNationality(from c: Country) {
        self.nationality = c.name
        self.nationalityCode = c.code // ISO-2
    }
    /// Set country of issue từ Country (đồng bộ name + code)
    mutating func applyIssueCountry(from c: Country) {
        self.countryOfIssue = c.name
        self.countryOfIssueCode = c.code // ISO-2
        self.passportIssueCountryCode = c.code // nếu bạn vẫn dùng field này
    }
}

extension PassengerEntry {

    /// Passenger đã nhập đủ thông tin bắt buộc để submit
    var isComplete: Bool {

        let required = [
            title,
            firstName,
            lastName,
            dob,
            nationality,
            idOrPassport,
            countryOfIssue,
            expiryDate
        ]

        // Không rỗng + không toàn space
        let hasAllRequired = required.allSatisfy {
            !$0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        }

        return hasAllRequired
    }
}


extension PassengerSlot {

    var index: Int {
        switch self {
        case .adult(let i):  return i
        case .child(let i):  return i
        case .infant(let i): return i
        }
    }

    var typeOrder: Int {
        switch self {
        case .adult:  return 0
        case .child:  return 1
        case .infant: return 2
        }
    }
}

extension PassengerSlot {
    var sortIndex: Int {
        switch self {
        case .adult(let i):
            return i
        case .child(let i):
            return 100 + i
        case .infant(let i):
            return 200 + i
        }
    }
}
