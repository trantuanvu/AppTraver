



import Foundation

// Model ExtraService
struct ExtraService: Decodable, Identifiable, Equatable {
    let behavior: String
    let checkInType: String
    let serviceName: String
    let flightDesignator: String
    let nameNumber: Int
    let relation: String
    let amount: Double
    let currencyCode: String
    let serviceId: String
    let type: String
    let mandatory: Bool

    var id: String { serviceId }

    // Parse số Kg từ description
    var parsedKg: Int {
        let lower = serviceName.lowercased()
        if let kgRange = lower.range(of: "kg") {
            let beforeKg = lower[..<kgRange.lowerBound]
            let comps = beforeKg.split(whereSeparator: { !$0.isNumber })
            if let last = comps.last, let val = Int(last) { return val }
        }
        let digits = lower.split(whereSeparator: { !$0.isNumber }).compactMap { Int($0) }
        return digits.max() ?? 0
    }
    
    // ✅ NEW: Lấy phần "2 bags" từ "2 bags - 60Kg"
     var bagInfo: String? {
         let lower = serviceName.lowercased()
         guard let kgRange = lower.range(of: "kg") else {
             return nil
         }

         // Lấy phần trước "kg" nhưng giữ nguyên chữ hoa/thường gốc
         let originalPrefix = serviceName[..<kgRange.lowerBound]

         // Tách theo dấu "-" nếu có: "2 bags - 60" -> ["2 bags ", " 60"]
         let components = originalPrefix.split(separator: "-", maxSplits: 1, omittingEmptySubsequences: true)

         let candidate: String
         if let first = components.first {
             candidate = String(first).trimmingCharacters(in: .whitespacesAndNewlines)
         } else {
             candidate = String(originalPrefix).trimmingCharacters(in: .whitespacesAndNewlines)
         }

         // Chỉ dùng nếu thực sự có chữ "bag" bên trong (tránh case text linh tinh)
         if candidate.lowercased().contains("bag") {
             return candidate
         } else {
             return nil
         }
     }
    

    // Text giá có symbol theo currency code
    func priceText() -> String {
        PriceUtils.formatSymbolOnly(currencyCode: currencyCode, amount: amount)
    }
}

// Model ExtraServiceResponse
struct ExtraServiceResponse: Decodable {
    let success: Bool
    let data: [String: [ExtraService]] // Dữ liệu trả về có dạng dictionary với khóa là string và giá trị là mảng ExtraService
    let currentTime: Int64?
    let traceId: String?
}
