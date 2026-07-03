//
//  FetchFlightPriceDetailsUseCase.swift
//  Eluxia
//
//  Created by admin on 12/10/25.
//

// FetchFlightPriceDetailsUseCase.swift
import Foundation

struct PriceDetailPayload {
    let items: [PriceDetailModel]
    let totalText: String   // already formatted 2 decimals with currency code
}

struct FetchFlightPriceDetailsUseCase {
    private let repo: FlightPriceDetailsRepository
    init(repo: FlightPriceDetailsRepository = FlightPriceDetailsRepositoryImpl()) {
        self.repo = repo
    }

    // Local helpers
    @inline(__always)
    private func toDouble(_ s: String) -> Double? {
        Double(s.trimmingCharacters(in: .whitespacesAndNewlines))
    }

    func execute(
        flightId: String,
        searchId: String,
        itineraryType: ItineraryType
    ) async throws -> PriceDetailPayload {

        let dto = try await repo.fetchPriceDetails(
            flightId: flightId,
            searchId: searchId,
            itineraryType: itineraryType
        )

        // Map rows (per pax amounts)
        let rows: [PriceDetailModel] = dto.priceDetailList.compactMap { item -> PriceDetailModel? in
            guard
                let fare = toDouble(item.flightFare),
                let tax  = toDouble(item.taxAndFee)
            else {
                return nil
            }

            return PriceDetailModel(
                passengerType: item.passengerCode,                     // "ADT"/"CHD"/"INF"
                quantity: item.quantity,
                currencyCode: item.currency.isEmpty ? dto.currency : item.currency,
                baseFare: fare,                                        // raw double; formatting later
                taxes: tax                                             // raw double; formatting later
            )
        }

        // Footer total — format from API "total" with 2 decimals and currency

        let totalDouble = toDouble(dto.total) ?? 0
        let totalText = PriceUtils.formatSymbolOnly(currencyCode: dto.currency, amount: totalDouble)
        return PriceDetailPayload(items: rows, totalText: totalText)

    }
}
