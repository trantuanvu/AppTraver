//
//  ResumePaymentTicketMapper.swift
//  Eluxia
//
//  Created by admin on 10/2/26.
//

import Foundation

enum ResumePaymentTicketMapper {

    static func mapTickets(
        summaries: [FlightSummary],
        totalPrice: Double
    ) -> (depart: TicketTypeModel?, `return`: TicketTypeModel?) {

        var depart: TicketTypeModel?
        var ret: TicketTypeModel?

        for summary in summaries {
            guard let segment = summary.flightSegments?.first else { continue }

            let ticket = mapTicket(summary: summary, segment: segment, totalPrice: totalPrice)

            switch summary.itineraryType {
            case .outbound:
                depart = ticket
            case .inbound:
                ret = ticket
            default:
                break
            }
        }

        return (depart, ret)
    }

    private static func mapTicket(
        summary: FlightSummary,
        segment: FlightSegment1,
        totalPrice: Double
    ) -> TicketTypeModel {

        let depTime = segment.departureTime ?? ""
        let arrTime = segment.arrivalTime ?? ""

        return TicketTypeModel(
            id: summary.bookingCode ?? UUID().uuidString,
            title: summary.airlines?.airlineInfos?.first?.name ?? "Unknown Airline",
            pricePerPax: 0,
            currency: "USD",
            cabinBaggage: "—",
            cabinName: "Economy",
            checkedBaggage: "—",
            reschedulable: false,
            refundable: false,
            flightId: summary.bookingCode,
            iconLink: summary.airlines?.iconLink ?? "",
            departDateText: String(depTime.prefix(10)),
            departTimeText: depTime.split(separator: "T").last.map { String($0.prefix(5)) } ?? "",
            arriveDateText: String(arrTime.prefix(10)),
            arriveTimeText: arrTime.split(separator: "T").last.map { String($0.prefix(5)) } ?? "",
            departCity: summary.originAirport?.cityName ?? "",
            departCode: summary.originAirport?.airportCode ?? "",
            arriveCity: summary.destinationAirport?.cityName ?? "",
            arriveCode: summary.destinationAirport?.airportCode ?? "",
            stops: (segment.stops ?? 0) == 0 ? "Direct" : "\(segment.stops ?? 0) stops",
            stopDurationText: "",
            avgPriceText: "",
            totalPrice: totalPrice,
            totalPax: 0
        )
    }
}
