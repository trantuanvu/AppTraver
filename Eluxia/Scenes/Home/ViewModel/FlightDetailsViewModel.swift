//
//  FlightDetailsViewModel.swift
//  Eluxia
//
//  Created by admin on 20/9/25.
//
import Foundation

enum FlightDetailsState: Equatable {
    case idle
    case loading
    case success([FlightItemTabDetail])
    case error(String)
}

@MainActor
final class FlightDetailsViewModel: ObservableObject {
    @Published var state: FlightDetailsState = .idle
    private let useCase: FetchFlightDetailsUseCase

    init(useCase: FetchFlightDetailsUseCase = FetchFlightDetailsUseCase()) {
        self.useCase = useCase
    }

    func load(
        flightId: String,
        searchId: String,
        itineraryType: ItineraryType
    ) async {
        state = .loading
        do {
            let items = try await useCase.execute(
                flightId: flightId,
                searchId: searchId,
                itineraryType: itineraryType
            )
            state = .success(items)
        } catch {
            state = .error(error.localizedDescription)
        }
    }
}
