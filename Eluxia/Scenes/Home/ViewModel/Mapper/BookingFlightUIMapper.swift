//
//  BookingFlightUIMapper.swift
//  Eluxia
//
//  Created by admin on 12/2/26.
//

import Foundation

enum BookingFlightUIMapper {

    static func mapSegments(
        from summaries: [FlightSummary]?
    ) -> [FlightItemTabDetail] {

        guard let summaries = summaries else { return [] }

        return summaries.flatMap { summary in
            summary.flightSegments?.map { segment in
                mapSegment(segment, airline: summary.airlines)
            } ?? []
        }
    }

    private static func mapSegment(
        _ segment: FlightSegment1,
        airline: FlightAirlines?
    ) -> FlightItemTabDetail {

        // ===== dùng lại logic từ FlightDetailsUIMapper =====

        let depDateText = FlightDetailsUIMapper.formatDisplayDate(fromISO: segment.departureTime ?? "")
        let depTimeText = FlightDetailsUIMapper.formatDisplayTime(fromISO: segment.departureTime ?? "")

        let arrDateText = FlightDetailsUIMapper.formatDisplayDate(fromISO: segment.arrivalTime ?? "")
        let arrTimeText = FlightDetailsUIMapper.formatDisplayTime(fromISO: segment.arrivalTime ?? "")

        let dep = FlightDetailsUIMapper.parseISO(segment.departureTime ?? "")
        let arr = FlightDetailsUIMapper.parseISO(segment.arrivalTime ?? "")

        let mins = segment.duration ?? max(0, Int(arr.timeIntervalSince(dep) / 60))
        let durationText = FlightDetailsUIMapper.formatHM(minutes: mins)

        let cabin   = FlightDetailsUIMapper.formatCabinBaggage(segment.cabinBaggage?.value)
        let checked = FlightDetailsUIMapper.formatCheckedBaggage(segment.checkingBaggage?.value)

        let layoverInfo: String? = {
            guard let lv = segment.layover, lv > 0 else { return nil }
            let lvText = FlightDetailsUIMapper.formatHM(minutes: lv)
            let aptName = segment.destinationAirport?.airportName ?? ""
            let aptCode = segment.destinationAirport?.airportCode ?? ""
            return "\(lvText) layover • \(aptName) (\(aptCode))"
        }()

        return FlightItemTabDetail(
            departureTime: depTimeText,
            departureDate: depDateText,
            departureCity: segment.originAirport?.cityName ?? "",
            departureCode: segment.originAirport?.airportCode ?? "",
            departureAirport: segment.originAirport?.airportName ?? "",
            duration: durationText,
            airlineLogo: airline?.iconLink ?? "",
            airlineName: airline?.airlineInfos?.first?.name ?? "",
            cabinClass: segment.cabinName ?? "Economy",
            flightNumber: "\(segment.marketingCarrierCode ?? "") \(segment.marketingFlightNumber ?? "")",
            equipment: segment.equipment ?? "",
            cabinBaggage: cabin,
            checkedBaggage: checked,
            arrivalTime: arrTimeText,
            arrivalDate: arrDateText,
            arrivalCity: segment.destinationAirport?.cityName ?? "",
            arrivalCode: segment.destinationAirport?.airportCode ?? "",
            arrivalAirport: segment.destinationAirport?.airportName ?? "",
            layoverInfo: layoverInfo
        )
    }
}
