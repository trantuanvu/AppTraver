


import Foundation
import SwiftUI
import Combine
import SwiftData

@MainActor
final class ReturnFlightViewModel: ObservableObject {
    
    // MARK: - Identity
    nonisolated let id = UUID()
    nonisolated static func == (lhs: ReturnFlightViewModel, rhs: ReturnFlightViewModel) -> Bool { lhs.id == rhs.id }
    nonisolated func hash(into hasher: inout Hasher) { hasher.combine(id) }

    // MARK: - UI State
    @Published var activeSheet: ActiveBottomSheet = .none
    @Published var state: SearchScreenState = .loading

    // === Sort Options ===
    @Published var sortOptions: [String] = [
        "Lowest price", "Fastest", "Earliest departure", "Latest departure", "Earliest arrival", "Latest arrival"
    ]
    @Published var selectedSort: String = "Lowest price"
    @Published var sortCodeByTitle: [String: String] = [:]

    // === Filter Options ===
    @Published var stopsOptions: [FilterOption] = [
        .init(id: "Direct",  label: "Direct",  rightLabel: nil),
        .init(id: "OneStop", label: "1 stop",  rightLabel: nil)
    ]
    @Published var airlinesOptions: [FilterOption] = []
    @Published var selectedStops: Set<String> = []
    @Published var selectedAirlines: Set<String> = []

    // Time Buckets (same as SelectFlightViewModel)
    @Published var departureTimes: [TimeOption] = [
        .init(id: "night_morning",  imageName: "sunrise", title: "Night to Morning",  subtitle: "00:00 - 06:00"),
        .init(id: "morning_noon",   imageName: "sun",     title: "Morning to Noon",   subtitle: "06:00 - 12:00"),
        .init(id: "noon_afternoon", imageName: "sunset",  title: "Noon to Afternoon", subtitle: "12:00 - 18:00"),
        .init(id: "afternoon_night",imageName: "moon",    title: "Afternoon to Night",subtitle: "18:00 - 00:00")
    ]
    @Published var selectedDepartureTimeIDs: Set<String> = []
    @Published var selectedArrivalTimeIDs: Set<String> = []

    // Duration and Budget
    @Published var durationMin: Double = 0
    @Published var durationMax: Double = 24
    @Published var budgetMin: Double = 0
    @Published var budgetMax: Double = 1000

    // Session ID tracking
    @Published private(set) var currentSessionId: String? = nil

    // MARK: - Data for UI
    @Published var allFlights: [FlightItem] = []
    @Published var cheapestFlights: [FlightItem] = []

    // MARK: - Init
    init() {
        state = .loading
    }

    // MARK: - Apply Filter & Sort Logic

    func applySort(_ flights: [FlightItem]) -> [FlightItem] {
        switch selectedSort {
        case "Lowest price":
            return flights.sorted { $0.totalPrice < $1.totalPrice }
        case "Fastest":
            return flights.sorted {
                // Chuyển departureTime và arrivalTime từ String sang Date
                let departureDateA = DateUtils.date(from: $0.departureTime)
                let arrivalDateA = DateUtils.date(from: $0.arrivalTime)
                let departureDateB = DateUtils.date(from: $1.departureTime)
                let arrivalDateB = DateUtils.date(from: $1.arrivalTime)
                
                let durationA = arrivalDateA.timeIntervalSince(departureDateA)
                let durationB = arrivalDateB.timeIntervalSince(departureDateB)
                
                return durationA < durationB
            }
        case "Earliest departure":
            return flights.sorted { $0.departureDateValue < $1.departureDateValue }
        case "Latest departure":
            return flights.sorted { $0.departureDateValue > $1.departureDateValue }
        case "Earliest arrival":
            return flights.sorted { $0.arrivalDateValue < $1.arrivalDateValue }
        case "Latest arrival":
            return flights.sorted { $0.arrivalDateValue > $1.arrivalDateValue }
        default:
            return flights
        }
    }

    // MARK: - Filter UI helpers

    func buildFilterFromUI() -> FlightFilter {
        var filter = FlightFilter()

        // Filter Stops
        if !selectedStops.isEmpty {
            filter.stopTypes = selectedStops
        }

        // Filter Airlines
        if !selectedAirlines.isEmpty {
            filter.airlineCodes = selectedAirlines
        }

        // Duration (convert to minutes for backend)
        filter.durationRange = Int(durationMin * 60)...Int(durationMax * 60)

        // Budget
        filter.budgetRange = budgetMin...budgetMax

        // Time buckets
        func buckets(from ids: Set<String>) -> Set<Int> {
            var s = Set<Int>()
            if ids.contains("night_morning")   { s.insert(0) }
            if ids.contains("morning_noon")    { s.insert(1) }
            if ids.contains("noon_afternoon")  { s.insert(2) }
            if ids.contains("afternoon_night") { s.insert(3) }
            return s
        }
        filter.depBuckets = buckets(from: selectedDepartureTimeIDs)

        return filter
    }

    // MARK: - Apply Filter & Sort when Search is Performed
    func applyResults(all: [FlightItem]) {
        self.allFlights = all
        if let cheapest = all.min(by: { $0.totalPrice < $1.totalPrice }) {
            self.cheapestFlights = [cheapest]
        } else {
            self.cheapestFlights = []
        }
        self.state = all.isEmpty ? .empty : .results
    }

    // MARK: - Loading Flights from Local
    func loadFromLocal(ctx: ModelContext, sessionId: String?) async {
        guard let raw = sessionId, !raw.isEmpty else {
            applyResults(all: [])
            return
        }
        do {
            let fd = FetchDescriptor<SDSearchSession>(predicate: #Predicate { $0.searchId == raw })
            guard let session = try ctx.fetch(fd).first else {
                applyResults(all: [])
                return
            }

            let sdFlights = Array(session.flights)
            let mapped = sdFlights.map { FlightUIMapper.map($0) }
            let sortedFlights = applySort(mapped)

            applyResults(all: sortedFlights)
        } catch {
            setError(error.localizedDescription)
        }
    }

    // MARK: - Error Handling
    private func setError(_ message: String) {
        self.allFlights = []
        self.cheapestFlights = []
        self.state = .error(message)
    }

    // MARK: - Reset Filter
    func resetAll() {
        selectedStops.removeAll()
        selectedAirlines.removeAll()
        selectedDepartureTimeIDs.removeAll()

        durationMin = 0
        durationMax = 24
        budgetMin = 0
        budgetMax = 1000
    }
}


