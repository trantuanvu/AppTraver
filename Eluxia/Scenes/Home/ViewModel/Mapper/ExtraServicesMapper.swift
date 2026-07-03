


// ExtraServicesMapper.swift
import Foundation

enum ExtraServicesMapper {
    
    
    /// Lấy cabin header (không có serviceId, type Baggage)
        static func extractCabinHeader(from raw: [ExtraServiceDTO]) -> String? {
            guard let header = raw.first(where: { $0.serviceId == nil && ($0.type?.caseInsensitiveCompare("Baggage") == .orderedSame) }) else {
                return nil
            }
            return header.checking ?? header.checking
        }

        /// Lọc chỉ các item extra thực sự
        static func mapExtraServices(from raw: [ExtraServiceDTO], desiredType: String) -> [ExtraService] {
            raw.compactMap { dto in
                guard let t = dto.type, t.caseInsensitiveCompare(desiredType) == .orderedSame else { return nil }
                guard let sid = dto.serviceId,
                      let title = dto.serviceName,
                      let amt = dto.amount,
                      let cc = dto.currencyCode
                else { return nil }
                
                return ExtraService(
                    behavior: dto.behavior ?? "",
                    checkInType: dto.checkInType ?? "",
                    serviceName: title,
                    flightDesignator: dto.flightDesignator ?? "",
                    nameNumber: dto.nameNumber ?? 0,
                    relation: dto.relation ?? "",
                    amount: amt,
                    currencyCode: cc,
                    serviceId: sid,
                    type: t,
                    mandatory: dto.mandatory ?? false
                )
            }
        }
    

  
//    static func pickRawArray(
//        envelope: ExtraServicesEnvelope,
//        preferBookingId: String?
//    ) -> [ExtraServiceDTO] {
//
//        if let id = preferBookingId,
//           let arr = envelope.data[id],
//           arr.contains(where: { $0.serviceId != nil }) {
//            return arr
//        }
//
//        // 🔥 fallback: tìm cái nào có service thật
//        for arr in envelope.data.values {
//            if arr.contains(where: { $0.serviceId != nil }) {
//                return arr
//            }
//        }
//
//        return []
//    }
//
    
    static func pickRawArray(
        envelope: ExtraServicesEnvelope,
        preferBookingId: String?
    ) -> [ExtraServiceDTO] {

        guard let id = preferBookingId else {
            return []
        }

        return envelope.data[id] ?? []
    }
    

    // [NEW] Tách số KG từ chuỗi "20KG", " 7 kg ",...; nếu "SB" hoặc không có số => nil
    private static func extractKg(_ s: String?) -> Int? {
        guard let s = s else { return nil }
        let upper = s.uppercased()
        // Nếu không có chữ số, coi như nil (ví dụ "SB")
        let nums = upper.split(whereSeparator: { !$0.isNumber }).compactMap { Int($0) }
        return nums.first
    }

    // [NEW] Tìm dòng header (không có serviceId & amount), lấy checking/cabin -> số KG
    static func parseIncludedKg(from raw: [ExtraServiceDTO]) -> Int? {
        // Một số backend có thể trả nhiều dòng header — lấy dòng đầu match type "Baggage" trước
        if let header = raw.first(where: { $0.serviceId == nil && $0.amount == nil && ($0.type?.caseInsensitiveCompare("Baggage") == .orderedSame) }) {
            if let n = extractKg(header.checking) { return n }
            if let n = extractKg(header.cabin) { return n }
        }
        // Nếu không quét được theo điều kiện trên, thử relaxed header (chỉ cần thiếu serviceId/amount)
        if let header = raw.first(where: { $0.serviceId == nil && $0.amount == nil }) {
            if let n = extractKg(header.checking) { return n }
            if let n = extractKg(header.cabin) { return n }
        }
        return nil
    }

    // (GIỮ NGUYÊN) Map mảng có đủ dữ liệu ra model hiển thị
    static func map(
        envelope: ExtraServicesEnvelope,
        preferBookingId: String?,
        desiredType: String // "Baggage" | "Meal"
    ) -> [ExtraService] {

        // [CHANGE] dùng helper pickRawArray
        let raw: [ExtraServiceDTO] = pickRawArray(envelope: envelope, preferBookingId: preferBookingId)


        
        
        let cleaned: [ExtraService] = raw.compactMap { (dto: ExtraServiceDTO) -> ExtraService? in
                    // FIX: lọc theo type như cũ
                    guard let t = dto.type,
                          t.caseInsensitiveCompare(desiredType) == .orderedSame else {
                        return nil
                    }

                    // FIX: dùng description cho Baggage, serviceName cho Meal
                    let rawTitle = dto.serviceName 

                    guard
                        let sid = dto.serviceId?.trimmingCharacters(in: .whitespacesAndNewlines), !sid.isEmpty,
                        let title = rawTitle?.trimmingCharacters(in: .whitespacesAndNewlines), !title.isEmpty,
                        let amt  = dto.amount,
                        let cc   = dto.currencyCode?.trimmingCharacters(in: .whitespacesAndNewlines), !cc.isEmpty
                    else {
                        return nil // header/thiếu field → bỏ
                    }

            return ExtraService(
                behavior: dto.behavior ?? "",
                checkInType: dto.checkInType ?? "",
                serviceName: title,
                flightDesignator: dto.flightDesignator ?? "",
                nameNumber: dto.nameNumber ?? 0,
                relation: dto.relation ?? "",
                amount: amt,
                currencyCode: cc,
                serviceId: sid,
                type: t,
                mandatory: dto.mandatory ?? false
            )
        }

        return cleaned.sorted { $0.parsedKg < $1.parsedKg }
    }
}
