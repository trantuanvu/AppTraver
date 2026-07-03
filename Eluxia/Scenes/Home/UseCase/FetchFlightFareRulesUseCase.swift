//
//  FetchFlightFareRulesUseCase.swift
//  Eluxia
//
//  Created by admin on 12/10/25.
//


// FetchFlightFareRulesUseCase.swift
import Foundation

struct FetchFlightFareRulesUseCase {
    private let repo: FlightFareRulesRepository
    init(repo: FlightFareRulesRepository = FlightFareRulesRepositoryImpl()) {
        self.repo = repo
    }

    func execute(flightId: String,searchId: String, itineraryType: ItineraryType) async throws -> [FareRuleItem] {
        let segments = try await repo.fetchFareRules(flightId: flightId,searchId: searchId,itineraryType: itineraryType)

        // Flatten segments -> items the tab can render
        // (We keep Category as-is; Rules may contain long paragraphs and "~" anchors.)
        var result: [FareRuleItem] = []

        for seg in segments {
            // Optional: a thin header row for the segment route (uncomment if you want it visible)
            // let routeTitle = "\(seg.originAirport.airportCode) → \(seg.destinationAirport.airportCode)"
            // result.append(FareRuleItem(category: "Route", rules: routeTitle))

            for d in seg.ruleDetailResList {
                result.append(FareRuleItem(category: d.Category, rules: d.Rules))
            }
        }
        return result
    }
}
