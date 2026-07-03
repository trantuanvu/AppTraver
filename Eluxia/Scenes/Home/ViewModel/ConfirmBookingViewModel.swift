//
//  ConfirmBookingViewModel.swift
//  Eluxia
//
//  Created by admin on 30/1/26.
//

import Foundation

@MainActor
final class ConfirmBookingViewModel: ObservableObject,Identifiable {

    let id = UUID()    
    // ===== INPUT =====
    let data: ConfirmBookingData

    // ===== OUTPUT CHO UI =====
    @Published var detailSegments: [FlightItemTabDetail] = []
    @Published var priceItems: [PriceDetailModel] = []
    @Published var priceTotalText: String = ""
    @Published var fareItems: [FareRuleItem] = []

    // MARK: - Init
    init(data: ConfirmBookingData) {
        self.data = data
        mapAll()
    }

    // =====================================================
    // MARK: - MAP ALL
    // =====================================================
    private func mapAll() {
        mapSegments()
        mapPrice()
        mapFareRules()
    }

    // =====================================================
    // MARK: - MAP FLIGHT SEGMENTS
    // =====================================================
   func mapSegments() {
        guard let summaries = data.flightSummary else { return }

        detailSegments = summaries.flatMap { summary in
            (summary.flightSegments ?? []).map { seg in

                FlightItemTabDetail(
                    departureTime: seg.departureTime ?? "",
                    departureDate: "", // backend KHÔNG có
                    departureCity: seg.originAirport?.cityName ?? "",
                    departureCode: seg.originAirport?.airportCode ?? "",
                    departureAirport: seg.originAirport?.airportName ?? "",

                    duration: "\(seg.duration ?? 0) phút",

                    airlineLogo: summary.airlines?.iconLink ?? "",
                    airlineName: summary.airlines?.airlineInfos?.first?.name ?? "",
                    cabinClass: "", // backend KHÔNG có
                    flightNumber: seg.marketingFlightNumber ?? "",
                    equipment: seg.equipment ?? "",
                    cabinBaggage: "", // backend KHÔNG có
                    checkedBaggage: "", // backend KHÔNG có

                    arrivalTime: seg.arrivalTime ?? "",
                    arrivalDate: "", // backend KHÔNG có
                    arrivalCity: seg.destinationAirport?.cityName ?? "",
                    arrivalCode: seg.destinationAirport?.airportCode ?? "",
                    arrivalAirport: seg.destinationAirport?.airportName ?? "",

                    layoverInfo: seg.layover != nil
                        ? "Layover \(seg.layover!) phút"
                        : nil
                )
            }
        }
    }


    // =====================================================
    // MARK: - MAP PRICE
    // =====================================================
  func mapPrice() {
        guard let price = data.bookingPriceDetail else { return }

        priceItems = (price.priceDetails ?? []).map {
            PriceDetailModel(
                passengerType: $0.passengerType ?? "",
                quantity: $0.quantity ?? 0,
                currencyCode: $0.currencyCode ?? price.currencyCode ?? "",
                baseFare: $0.baseFare ?? 0,
                taxes: $0.taxesFee ?? 0
            )
        }

        if let total = price.totalAmount {
            priceTotalText = PriceUtils.formatPrice(
                currencyCode: price.currencyCode ?? "",
                amount: total
            )
        }
    }



    // =====================================================
    // MARK: - MAP FARE RULES
    // =====================================================
 func mapFareRules() {
        guard let summaries = data.flightSummary else { return }

        fareItems = summaries.flatMap { summary in
            (summary.fareRule ?? []).flatMap { rule in
                (rule.ruleDetailResList ?? []).map {
                    FareRuleItem(
                        category: $0.category ?? "",
                        rules: $0.rules ?? ""
                    )
                }
            }
        }
    }

}

