//
//  FlightLocalMapper.swift
//  Eluxia
//
//  Created by admin on 8/10/25.
//


//  FlightLocalMapper.swift
//  Eluxia
//
//  Created by admin on 8/10/25.
//

//  FlightLocalMapper.swift
//  Eluxia

//import Foundation
//import SwiftData
//
//enum FlightMapError: Error { case emptyData, dateParse }
//
//private let dtfLocal: DateFormatter = {
//    let f = DateFormatter()
//    f.dateFormat = "yyyy-MM-dd'T'HH:mm:ss"
//    f.timeZone = .current
//    f.locale = Locale(identifier: "en_US_POSIX")
//    return f
//}()
//
//private func toDouble(_ s: String?) -> Double? {
//    guard let s, !s.isEmpty else { return nil }
//    return Double(s)
//}
//
//// MARK: - Save session + flights (bỏ filter/sort)
//@MainActor
//func saveToLocal(from data: SearchData, ctx: ModelContext) throws -> SDSearchSession {
//    // MUST: capture scalar trước khi đưa vào #Predicate
//    let sid = data.searchId
//
//    // Xoá session cũ nếu trùng searchId
//    let fdOld = FetchDescriptor<SDSearchSession>(
//        predicate: #Predicate { $0.id == sid }
//    )
//    if let old = try ctx.fetch(fdOld).first {
//        ctx.delete(old)
//        try ctx.save()
//    }
//
//    // Tạo session mới
//    let expAt = Date().addingTimeInterval(TimeInterval(data.expTimeInMillisecond) / 1000.0)
//    let session = SDSearchSession(
//        id: sid,
//        flightSessionId: data.flightSessionId,
//        expTTLms: data.expTimeInMillisecond,
//        expAt: expAt
//    )
//    ctx.insert(session)
//
//    // Gom danh sách flights (cheapest + flightResult) và de-dup theo id
//    var flights = data.flightResult
//    if let cheapest = data.cheapestFlight, flights.contains(where: { $0.id == cheapest.id }) == false {
//        flights.insert(cheapest, at: 0)
//    }
//
//    var seen = Set<String>()
//    for f in flights where seen.insert(f.id).inserted {
//        guard
//            let dep = dtfLocal.date(from: f.departureDateTime),
//            let arr = dtfLocal.date(from: f.arrivalDateTime)
//        else { continue }
//
//        let primary = f.airlineItinerary.airlineInfos.first
//
//        let local = SDFlight(
//            id: f.id,
//            airlineName: primary?.name ?? primary?.airlineAgency ?? primary?.code ?? "",
//            airlineCode: primary?.code ?? "",
//            airlineIconLink: primary?.iconLink,
//            itineraryIconLink: f.airlineItinerary.iconLink,
//            airlineAgency: primary?.airlineAgency,
//            airlineAgencyCode: primary?.agencyCode,
//            fromCode: f.originAirport.airportCode,
//            fromCity: f.originAirport.cityName,
//            toCode: f.destinationAirport.airportCode,
//            toCity: f.destinationAirport.cityName,
//            depart: dep,
//            arrive: arr,
//            // API trả về String -> local Double (tôn trọng kiểu API ở lớp Model mạng)
//            totalPrice: Double(f.totalPrice) ?? 0,
//            avgPrice: toDouble(f.avgPrice),
//            currency: f.currency,
//            totalDuration: f.totalDuration,
//            stops: f.stops,
//            stopType: f.stopType,
//            cabinType: f.cabinType,
//            cabinName: f.cabinName,
//            fareType: f.fareType,
//            reschedulable: f.reschedulable ?? false,
//            refundable: f.refundable ?? false,
//            selected: f.selected ?? false,
//            itineraryType: f.itineraryType,
//            session: session
//        )
//        ctx.insert(local)
//        session.flights.append(local)
//    }
//
//    try ctx.save()
//    return session
//}
