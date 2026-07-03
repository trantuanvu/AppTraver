

//
//  SelectFlightViewModel.swift
//  Eluxia / K-Fly


import Foundation
import SwiftUI
import Combine
import SwiftData

// MARK: - UI enums

enum ActiveBottomSheet { case none, traveler, sort, filter, changeFlight, details,
    stops,airlines,time,duration,budget
}
enum SearchScreenState: Equatable { case loading, results, empty, error(String) }
enum FlightSessionMode {
    case depart
    case `return`
}

enum FlightSheet: Identifiable, Equatable {
    
    case sort
    case filterMain
    case stops
    case airlines
    case time
    case duration
    case budget

    var id: String {
        switch self {
        case .sort: return "sort"
        case .filterMain: return "filterMain"
        case .stops: return "stops"
        case .airlines: return "airlines"
        case .time: return "time"
        case .duration: return "duration"
        case .budget: return "budget"
        }
    }
}


@MainActor
final class SelectFlightViewModel: ObservableObject, Identifiable, Hashable {

    // Identity
    nonisolated let id = UUID()
    nonisolated static func == (lhs: SelectFlightViewModel, rhs: SelectFlightViewModel) -> Bool { lhs.id == rhs.id }
    nonisolated func hash(into hasher: inout Hasher) { hasher.combine(id) }
    
    var isDurationChanged: Bool {
        !nearlyEqual(durationMin, defaultDurationMin) ||
        !nearlyEqual(durationMax, defaultDurationMax)
    }

    var isBudgetChanged: Bool {
        !nearlyEqual(budgetMin, defaultBudgetMin) ||
        !nearlyEqual(budgetMax, defaultBudgetMax)
    }

    // MARK: - UI state
   // @Published var activeSheet: ActiveBottomSheet = .none
    @Published var activeSheet: ActiveBottomSheet = .none {
        didSet {
            if activeSheet != .details {
                detailsTask?.cancel()
                priceTask?.cancel()
                fareTask?.cancel()
            }
        }
    }
    @Published var openedFromReturnScreen = false
    @Published var tripType: TripType = .oneWay
    @Published var showChangeFlight: Bool = false
    @Published var state: SearchScreenState = .loading

    // === Sort (UI hiển thị title; nội bộ map title -> code) ===
    @Published var sortOptions: [String] = [
        "Lowest price","Fastest","Earliest departure","Latest departure","Earliest arrival","Latest arrival"
    ]
    @Published var sortCodeByTitle: [String: String] = [:] // "Lowest price" -> "LOWEST_PRICE"
    // === Filter (UI State) ===
//    @Published var stopsOptions: [FilterOption] = [
//        .init(id: "Direct",  label: "Direct",  rightLabel: nil),
//        .init(id: "OneStop", label: "1 stop",  rightLabel: nil)
//    ]
   // @Published var airlinesOptions: [FilterOption] = []

    // Time buckets (logic cũ)
    @Published var departureTimes: [TimeOption] = [
        .init(id: "night_morning",  imageName: "sunrise", title: "Night to Morning",  subtitle: "00:00 - 06:00"),
        .init(id: "morning_noon",   imageName: "sun",     title: "Morning to Noon",   subtitle: "06:00 - 12:00"),
        .init(id: "noon_afternoon", imageName: "sunset",  title: "Noon to Afternoon", subtitle: "12:00 - 18:00"),
        .init(id: "afternoon_night",imageName: "moon",    title: "Afternoon to Night",subtitle: "18:00 - 00:00")
    ]
   // @Published var arrivalTimes: [TimeOption] = []
    @Published var arrivalTimes: [TimeOption] = [
        .init(id: "night_morning",  imageName: "sunrise", title: "Night to Morning",  subtitle: "00:00 - 06:00"),
        .init(id: "morning_noon",   imageName: "sun",     title: "Morning to Noon",   subtitle: "06:00 - 12:00"),
        .init(id: "noon_afternoon", imageName: "sunset",  title: "Noon to Afternoon", subtitle: "12:00 - 18:00"),
        .init(id: "afternoon_night",imageName: "moon",    title: "Afternoon to Night",subtitle: "18:00 - 00:00")
    ]
    
    // fix update :
    // MARK: - FILTER UI STATE (TÁCH RIÊNG DEPART / RETURN)

    // Stops Options
    @Published private var departStopsOptions: [FilterOption] = [
        .init(id: "Direct",  label: "Direct",  rightLabel: nil),
        .init(id: "OneStop", label: "1 stop",  rightLabel: nil)
    ]

    @Published private var returnStopsOptions: [FilterOption] = [
        .init(id: "Direct",  label: "Direct",  rightLabel: nil),
        .init(id: "OneStop", label: "1 stop",  rightLabel: nil)
    ]

    // Airlines Options
    @Published private var departAirlinesOptions: [FilterOption] = []
    @Published private var returnAirlinesOptions: [FilterOption] = []

    // Computed UI datasource
    var stopsOptions: [FilterOption] {
        activeMode == .depart
        ? departStopsOptions
        : returnStopsOptions
    }
//test-3
    var airlinesOptions: [FilterOption] {
        activeMode == .depart
        ? departAirlinesOptions
        : returnAirlinesOptions
    }
    
  //  @Published var airlinesOptions: [FilterOption] = []
    
    // 🟢 FIX: tách session riêng cho depart / return
    @Published private(set) var departSessionId: String? = nil
    @Published private(set) var returnSessionId: String? = nil

    @Published private(set) var departFlightSessionId: String? = nil
    @Published private(set) var returnFlightSessionId: String? = nil
    
    var selectedStops: Set<String> {
        get {
            activeMode == .depart
            ? departFilterState.selectedStops
            : returnFilterState.selectedStops
        }
        set {
            updateFilter(for: activeMode) {
                   $0.selectedStops = newValue
               }
        }
    }

    
    var selectedAirlines: Set<String> {
        get { activeMode == .depart ? departFilterState.selectedAirlines : returnFilterState.selectedAirlines }
        set { updateFilter(for: activeMode)  { $0.selectedAirlines = newValue } }
    }
    

    var selectedDepartureTimeIDs: Set<String> {
        get { activeMode == .depart ? departFilterState.selectedDepartureTimeIDs : returnFilterState.selectedDepartureTimeIDs }
        set { updateFilter(for: activeMode) { $0.selectedDepartureTimeIDs = newValue } }
    }

    var selectedArrivalTimeIDs: Set<String> {
        get { activeMode == .depart ? departFilterState.selectedArrivalTimeIDs : returnFilterState.selectedArrivalTimeIDs }
        set { updateFilter(for: activeMode) { $0.selectedArrivalTimeIDs = newValue } }
    }
    
    var durationMin: Double {
        get { activeMode == .depart ? departFilterState.durationMin : returnFilterState.durationMin }
        set { updateFilter(for: activeMode) { $0.durationMin = newValue } }
    }

    var durationMax: Double {
        get { activeMode == .depart ? departFilterState.durationMax : returnFilterState.durationMax }
        set { updateFilter(for: activeMode) { $0.durationMax = newValue } }
    }
    
    var defaultDurationMin: Double {
        get {
            activeMode == .depart
            ? departFilterState.defaultDurationMin
            : returnFilterState.defaultDurationMin
        }
        set { updateFilter(for: activeMode){ $0.defaultDurationMin = newValue } }
    }

    var defaultDurationMax: Double {
       
        get {
            activeMode == .depart
            ? departFilterState.defaultDurationMax
            : returnFilterState.defaultDurationMax
        }
        set { updateFilter(for: activeMode) { $0.defaultDurationMax = newValue } }
    }
    
    var budgetMin: Double {
        get { activeMode == .depart ? departFilterState.budgetMin : returnFilterState.budgetMin }
        set { updateFilter(for: activeMode) { $0.budgetMin = newValue } }
    }

    var budgetMax: Double {
        get { activeMode == .depart ? departFilterState.budgetMax : returnFilterState.budgetMax }
        set { updateFilter(for: activeMode) { $0.budgetMax = newValue } }
    }
   
    var defaultBudgetMin: Double {
  
        get {
            activeMode == .depart
            ? departFilterState.defaultBudgetMin
            : returnFilterState.defaultBudgetMin
        }
        set { updateFilter(for: activeMode) { $0.defaultBudgetMin = newValue } }
    }

    var defaultBudgetMax: Double {
       
        get {
            activeMode == .depart
            ? departFilterState.defaultBudgetMax
            : returnFilterState.defaultBudgetMax
        }
        set { updateFilter(for: activeMode) { $0.defaultBudgetMax = newValue } }
    }
    
    
    var selectedSort: String {
        get { activeMode == .depart ? departFilterState.selectedSort : returnFilterState.selectedSort }
        set { updateFilter(for: activeMode) { $0.selectedSort = newValue } }
    }
    
    // MARK: - Duration (SLIDER RANGE)
    var durationLowerBound: Double {
      
        get {
            activeMode == .depart
            ? departFilterState.defaultDurationMin
            : returnFilterState.defaultDurationMin
        }
        set {
            updateFilter(for: activeMode) { $0.defaultDurationMin = newValue }
        }
    }

    var durationUpperBound: Double {
        
        get {
            activeMode == .depart
            ? departFilterState.defaultDurationMax
            : returnFilterState.defaultDurationMax
        }
        set {
            updateFilter(for: activeMode) { $0.defaultDurationMax = newValue }
        }
    }
    
    // MARK: - Budget (SLIDER RANGE)

    var budgetLowerBound: Double {
       
        get {
            activeMode == .depart
            ? departFilterState.defaultBudgetMin
            : returnFilterState.defaultBudgetMin
        }
        set {
            updateFilter(for: activeMode) { $0.defaultBudgetMin = newValue }
        }
    }

    var budgetUpperBound: Double {
       
        get {
            activeMode == .depart
            ? departFilterState.defaultBudgetMax
            : returnFilterState.defaultBudgetMax
        }
        set {
            updateFilter(for: activeMode) { $0.defaultBudgetMax = newValue }
        }
    }
    
    private func updateFilter(
        for mode: FlightSessionMode,
        _ update: (inout FlightFilterState) -> Void
    ) {

        if mode == .depart {
            update(&departFilterState)
        } else {
            update(&returnFilterState)
        }

        objectWillChange.send()
    }
    

    private func getFilterState(
        for mode: FlightSessionMode
    ) -> FlightFilterState {

        mode == .depart
        ? departFilterState
        : returnFilterState
    }

    private func setFilterState(
        _ state: FlightFilterState,
        for mode: FlightSessionMode
    ) {

        if mode == .depart {
            departFilterState = state
        } else {
            returnFilterState = state
        }
    }
    
    var currentSessionId: String? {
        activeMode == .depart
        ? departSessionId
        : returnSessionId
    }

    var currentFlightSessionId: String? {
        activeMode == .depart
        ? departFlightSessionId
        : returnFlightSessionId
    }
    
    private func nearlyEqual(_ a: Double, _ b: Double, eps: Double = 0.0001) -> Bool {
        abs(a - b) < eps
    }

    // Collapsible
    @Published var isStopsExpanded: Bool = true
    @Published var isAirlinesExpanded: Bool = false
    @Published var isFlyingTimeExpanded: Bool = true
    @Published var isDurationExpanded: Bool = true
    @Published var isBudgetExpanded: Bool = true

    // MARK: - Data cho UI
 
    @Published var departFlights: [FlightItem] = []
    @Published var departCheapest: [FlightItem] = []
    
    @Published var returnCheapest: [FlightItem] = []
    @Published var returnFlights: [FlightItem] = []

    // selection flow (giữ nguyên)
    @Published var selectedSummaryFlight: FlightItem? = nil
    @Published var selectedDetailFlight: FlightItem? = nil
    @Published var selectedDepartFlight: FlightItem? = nil
    @Published var selectedReturnFlight: FlightItem? = nil
    @Published var selectedDepartTicket: TicketTypeModel? = nil
    @Published var selectedReturnTicket: TicketTypeModel? = nil
    @Published var isDepartFlight: Bool = true
    
    // Details / Price / FareRule
    @Published var selectedDetailFlightItem: FlightItem? = nil
    @Published var detailSegments: [FlightItemTabDetail] = []
    @Published var isLoadingDetails: Bool = false
    @Published var detailsError: String? = nil
    private let fetchDetailsUC = FetchFlightDetailsUseCase()

    @Published var isLoadingPrice: Bool = false
    @Published var priceError: String? = nil
    @Published var priceItems: [PriceDetailModel] = []
    @Published var priceTotalText: String = ""
    private let fetchPriceUC = FetchFlightPriceDetailsUseCase()
    
    @Published var isLoadingFare: Bool = false
    @Published var fareError: String? = nil
    @Published var fareItems: [FareRuleItem] = []
    private let fetchFareUC = FetchFlightFareRulesUseCase()
    
    // MARK: - Race guards
    private func makeKey(for item: FlightItem) -> String {
        "\(item.flightId)|\(item.searchId)|\(item.itineraryType)"
    }

    private var detailsLastKey: String?
    private var priceLastKey:   String?
    private var fareLastKey:    String?

    private var detailsTask: Task<Void, Never>?
    private var priceTask:   Task<Void, Never>?
    private var fareTask:    Task<Void, Never>?
    // CACHE MODEL FROM DEPART AND RETURN
  
    private var departAllFlights: [FlightItem] = []
    private var returnAllFlights: [FlightItem] = []
    @Published var activeMode: FlightSessionMode = .depart
    //FILTER SORT
    private var departFilterState = FlightFilterState()
    private var returnFilterState = FlightFilterState()

    // ✅ Snapshot up-price card đã chọn (để PassengerInformationView dùng lại đúng UI)
     @Published var selectedDepartCard: UpPriceCardModel? = nil
     @Published var selectedReturnCard: UpPriceCardModel? = nil
     @Published private(set) var detailsFlightId: String? = nil
     @Published var departureDate: Date? = nil

    // MARK: - Init
    init() {
        state = .loading
        arrivalTimes = departureTimes // tránh UI crash
    }

    // MARK: - Public API

    func loadFromLocal(
        ctx: ModelContext,
        sessionId: String?,
        mode: FlightSessionMode,
        shouldResetFilters: Bool = true
    ) async {

        guard let raw = sessionId, !raw.isEmpty else {
            await MainActor.run {
                clearMode(mode)
                state = .empty
            }
            return
        }

        do {
            
            // MARK: - Fetch session
            var session: SDSearchSession?

            let fd1 = FetchDescriptor<SDSearchSession>(
                predicate: #Predicate { $0.searchId == raw }
            )
            session = try ctx.fetch(fd1).first

            if session == nil {
                let fd2 = FetchDescriptor<SDSearchSession>(
                    predicate: #Predicate { $0.flightSessionId == raw }
                )
                session = try ctx.fetch(fd2).first
            }

            guard let session else {
                await MainActor.run {
                    clearMode(mode)
                    state = .empty
                }
                return
            }

            // MARK: - Session tracking (FIX BUG STATE OLD)

            let oldSessionId =
                mode == .depart
                ? departSessionId
                : returnSessionId

            let isNewSession = (oldSessionId != session.searchId)
            // thêm mới :
            if isNewSession {

                await MainActor.run {
                    clearSessionData(for: mode)
                }
            }
            //

            if mode == .depart {

                departSessionId = session.searchId
                departFlightSessionId = session.flightSessionId

            } else {

                returnSessionId = session.searchId
                returnFlightSessionId = session.flightSessionId
            }
           
            
            rebuildFilterAndSortOptions(from: session,mode: mode)
            // chỉ 1 trong 2 thôi
            if shouldResetFilters || isNewSession {
               // resetFilters_(for: mode)
                resetFilters(for: mode)
            } else {
               // syncFilterDefaults(for: mode)
            }

            // MARK: - Sort
            let sortType = currentSort(mode: mode)
            let rawFlights = Array(session.flights)
            let sortedFlights = sort(rawFlights, by: sortType)

            // MARK: - Batch mapping (NO UI UPDATE HERE)
            let chunkSize = 40
            var accumulated: [FlightItem] = []
            accumulated.reserveCapacity(min(sortedFlights.count, 200))

            for i in stride(from: 0, to: sortedFlights.count, by: chunkSize) {

                try Task.checkCancellation()

                let end = min(i + chunkSize, sortedFlights.count)
                let batch = Array(sortedFlights[i..<end])

                let mapped: [FlightItem] = autoreleasepool {
                    batch.map { FlightUIMapper.map($0) }
                }

                accumulated.append(contentsOf: mapped)
            }

            // MARK: - FINAL UI UPDATE (ONLY ONCE)
            await MainActor.run {

                switch mode {
                case .depart:
                    departFlights = accumulated
                    departCheapest = extractCheapest(from: accumulated)

                case .return:
                    returnFlights = accumulated
                    returnCheapest = extractCheapest(from: accumulated)
                }

                state = accumulated.isEmpty ? .empty : .results
            }

            await MainActor.run {
                withAnimation {
                    activeSheet = .none
                }
            }

        } catch {
            await MainActor.run {
                setError(error.localizedDescription)
            }
        }
    }
    
    private func sessionId(for mode: FlightSessionMode) -> String? {
        mode == .depart
        ? departSessionId
        : returnSessionId
    }
    // Clear Data Filter:
    
    func clearStopsAndReload(ctx: ModelContext) async {
        selectedStops.removeAll()
        await applyLocalQuery(ctx: ctx, sessionId: sessionId(for: activeMode), mode: activeMode)
    }

    func clearAirlinesAndReload(ctx: ModelContext) async {
        selectedAirlines.removeAll()
        await applyLocalQuery(ctx: ctx, sessionId: sessionId(for: activeMode), mode: activeMode)
    }
    
    func clearTimeAndReload(ctx: ModelContext) async {
        selectedDepartureTimeIDs.removeAll()
        selectedArrivalTimeIDs.removeAll()
        await applyLocalQuery(ctx: ctx, sessionId: sessionId(for: activeMode), mode: activeMode)
    }
    
    func clearDurationAndReload(ctx: ModelContext) async {
        durationMin = defaultDurationMin
        durationMax = defaultDurationMax
        await applyLocalQuery(ctx: ctx, sessionId: sessionId(for: activeMode), mode: activeMode)
    }
    
    func clearBudgetAndReload(ctx: ModelContext) async {
        budgetMin = defaultBudgetMin
        budgetMax = defaultBudgetMax
        await applyLocalQuery(ctx: ctx, sessionId: sessionId(for: activeMode), mode: activeMode)
    }
    //
    
  func clearMode(_ mode: FlightSessionMode) {
        switch mode {
        case .depart:
            departFlights = []
            departCheapest = []

        case .return:
            returnFlights = []
            returnCheapest = []
        }
    }

    /// Chọn flight; trả true nếu đủ điều kiện navigate (giữ logic cũ)
    func selectFlight(_ flight: FlightItem, homeVM: HomeViewModel) -> Bool {
        switch homeVM.tripType {
        case .oneWay:
            selectedDetailFlight = flight
            return true
        case .roundTrip:
            if selectedSummaryFlight == nil {
                selectedSummaryFlight = flight
                homeVM.selectedSegmentIndex = 1
                return false
            } else {
                selectedDetailFlight = flight
                return true
            }
        }
    }
    
    func openDetailsFromBookingConfirmation(
        summaries: [FlightSummary]?
    ) {
        self.detailSegments = BookingFlightUIMapper.mapSegments(from: summaries)

        self.isLoadingDetails = false
        self.detailsError = nil

        self.activeSheet = .details
    }
   
//    func resetAll() {
//
//        resetFilters(for: .depart)
//        resetFilters(for: .return)
//
//        isStopsExpanded = true
//        isAirlinesExpanded = false
//        isFlyingTimeExpanded = true
//        isDurationExpanded = true
//        isBudgetExpanded = true
//    }
    func resetAll(for mode: FlightSessionMode) {

        resetFilters(for: mode)

        isStopsExpanded = true
        isAirlinesExpanded = false
        isFlyingTimeExpanded = true
        isDurationExpanded = true
        isBudgetExpanded = true
    }

   // func durationText() -> String { String(format: "%.0fh - %.0fh", durationMin, durationMax) }
    func durationText() -> String {
        "\(formatDuration(durationMin)) - \(formatDuration(durationMax))"
    }
    
    func budgetText() -> String {
        let min = currencyFormatter.string(from: NSNumber(value: budgetMin)) ?? "$0.00"
        let max = currencyFormatter.string(from: NSNumber(value: budgetMax)) ?? "$0.00"
        return "\(min) - \(max)"
    }
    
    private let currencyFormatter: NumberFormatter = {
        let nf = NumberFormatter()
        nf.numberStyle = .currency
        nf.currencySymbol = "$"
        nf.locale = Locale(identifier: "en_US")
        nf.minimumFractionDigits = 2
        nf.maximumFractionDigits = 2
        return nf
    }()
//test-4
    private func extractCheapest(from list: [FlightItem]) -> [FlightItem] {
       // guard let min = list.min(by: { $0.totalPrice < $1.totalPrice }) else { return [] }
        guard let min = list.min(by: {  ($0.avgPrice ?? $0.totalPrice) <  ($1.avgPrice ?? $1.totalPrice)}) else { return [] }
        return [min]
    }
    
    
    func selectedFilterCount(
        for mode: FlightSessionMode
    ) -> Int {

        let state = mode == .depart
        ? departFilterState
        : returnFilterState

        var c = 0

        if !state.selectedStops.isEmpty { c += 1 }
        if !state.selectedAirlines.isEmpty { c += 1 }
        if !state.selectedDepartureTimeIDs.isEmpty ||
           !state.selectedArrivalTimeIDs.isEmpty {
            c += 1
        }

        if !nearlyEqual(state.durationMin, state.defaultDurationMin)
            || !nearlyEqual(state.durationMax, state.defaultDurationMax) {
            c += 1
        }

        if !nearlyEqual(state.budgetMin, state.defaultBudgetMin)
            || !nearlyEqual(state.budgetMax, state.defaultBudgetMax) {
            c += 1
        }

        return c
    }

    // Deselect helpers
    func deselectSummary() { selectedSummaryFlight = nil }
    func deselectDetail()  { selectedDetailFlight = nil }

    // MARK: - APPLY FILTER/SORT LOCAL (khi bấm Done ở Filter/Sort)

    private func buildFilterFromUI(mode: FlightSessionMode,segmentIndex: Int? = nil) -> FlightFilter {
        
      
      //  activeMode = mode
        
        
        let state = mode == .depart
            ? departFilterState
            : returnFilterState
      
        var f = FlightFilter()
        f.segmentIndex = segmentIndex
        
    
        if !state.selectedAirlines.isEmpty {
            f.airlineCodes = state.selectedAirlines
        }

        if !state.selectedStops.isEmpty {
            f.stopTypes = state.selectedStops
        }

     
        let minMinutes = Int(floor(state.durationMin) * 60)   // 👈 FIX
        let maxMinutes = Int(ceil(state.durationMax) * 60)    // 👈 FIX

        f.durationRange = minMinutes...maxMinutes
        
        f.budgetRange = state.budgetMin...state.budgetMax

        func buckets(from ids: Set<String>) -> Set<Int> {
            var s = Set<Int>()
            if ids.contains("night_morning") { s.insert(0) }
            if ids.contains("morning_noon") { s.insert(1) }
            if ids.contains("noon_afternoon") { s.insert(2) }
            if ids.contains("afternoon_night") { s.insert(3) }
            return s
        }

        f.depBuckets = buckets(from: state.selectedDepartureTimeIDs)
        f.arrBuckets = buckets(from: state.selectedArrivalTimeIDs)

        return f
    }
    
    
    private func buildActiveFilter(segmentIndex: Int?) -> FlightFilterState {
        var base = (isDepartFlight ? departFilterState : returnFilterState)
       
        base.selectedStops = selectedStops
        base.selectedAirlines = selectedAirlines
        base.selectedDepartureTimeIDs = selectedDepartureTimeIDs
        base.selectedArrivalTimeIDs = selectedArrivalTimeIDs

        base.durationMin = durationMin
        base.durationMax = durationMax
        base.budgetMin = budgetMin
        base.budgetMax = budgetMax
        base.selectedSort = selectedSort

        return base
    }

    
    private func currentSort(mode: FlightSessionMode) -> FlightSort {

        let state = mode == .depart
            ? departFilterState
            : returnFilterState

        let code = sortCodeByTitle[state.selectedSort] ?? "LOWEST_PRICE"

        return mapSortCode(code)
    }

    private func mapSortCode(_ code: String) -> FlightSort {
        switch code {
        case "LOWEST_PRICE":              return .lowestPrice
        case "FASTEST":                   return .fastest
        case "EARLIEST_DEPARTURE_TIME":   return .earliestDep
        case "LATEST_DEPARTURE_TIME":     return .latestDep
        case "EARLIEST_ARRIVAL_TIME":     return .earliestArr
        case "LATEST_ARRIVAL_TIME":       return .latestArr
        default:                          return .lowestPrice
        }
    }
    
    // ✅ Cố định mapping code ↔ title cho sort
    private let defaultSortDisplay: [(code: String, title: String)] = [
        ("LOWEST_PRICE",             "Lowest price"),
        ("FASTEST",                  "Fastest"),
        ("EARLIEST_DEPARTURE_TIME",  "Earliest departure"),
        ("LATEST_DEPARTURE_TIME",    "Latest departure"),
        ("EARLIEST_ARRIVAL_TIME",    "Earliest arrival"),
        ("LATEST_ARRIVAL_TIME",      "Latest arrival")
    ]

    func applyLocalQuery(
        ctx: ModelContext,
        sessionId: String?,
        mode: FlightSessionMode,
        segmentIndex: Int? = nil,
        repo: FlightLocalRepository = FlightLocalRepositoryImpl()
    ) async {
        
        // add Log :
        print("===== APPLY LOCAL QUERY =====")
        print("mode:", mode)
        print("activeMode:", activeMode)
        print("selectedDepartureTimeIDs:", selectedDepartureTimeIDs)
        print("selectedArrivalTimeIDs:", selectedArrivalTimeIDs)
        print("selectedStops:", selectedStops)
        print("selectedAirlines:", selectedAirlines)
        print("duration:", durationMin, "-", durationMax)
        print("budget:", budgetMin, "-", budgetMax)
        //selectedAirlines
        print("selectedAirlines:",selectedAirlines)
        print("segmentIndex:",segmentIndex)
  
        print("MODE:", mode)
        print("FILTER STATE:", mode == .depart ? departFilterState : returnFilterState)
        
        print("===== SESSION DEBUG =====")
     
        print("VM DEPART SESSION:", departSessionId ?? "nil")
        print("VM RETURN SESSION:", returnSessionId ?? "nil")
        print("USING SESSION:", sessionId)
        
        guard let sid = sessionId, !sid.isEmpty else {
            await MainActor.run {
                state = .empty
            }
            return
        }

        await MainActor.run {
            state = .loading
        }

        do {
            var sdFlights = try repo.fetchFlights(
                sessionId: sid,
                filter:buildFilterFromUI(
                    mode: mode,
                    segmentIndex: segmentIndex
                ),
                sort: currentSort(mode: mode),
                ctx: ctx
            )
            
          
            sdFlights = sort(sdFlights, by: currentSort(mode: mode))
            let mapped = sdFlights.map { FlightUIMapper.map($0) }
         //   let isFiltering = selectedFilterCount > 0
            let isFiltering = selectedFilterCount(for: mode) > 0

            await MainActor.run {

                if mapped.isEmpty {

                    state = .empty

                    switch mode {

                    case .depart:
                        departFlights = []
                        departCheapest = []

                    case .return:
                        returnFlights = []
                        returnCheapest = []
                    }

                    return
                }

                if isFiltering {

                    switch mode {
                    case .depart:
                        departFlights = mapped
                        departCheapest = extractCheapest(from: mapped)

                    case .return:
                        returnFlights = mapped
                        returnCheapest = extractCheapest(from: mapped)
                    }
                    
                    state = .results
                } else {
                    // dùng system chuẩn giống loadFromLocal

                    switch mode {
                    case .depart:
                        departFlights = mapped
                        departCheapest = extractCheapest(from: mapped)

                    case .return:
                        returnFlights = mapped
                        returnCheapest = extractCheapest(from: mapped)
                    }
                    
                    state = .results
                }
            }

        } catch {
            await MainActor.run {
                setError(error.localizedDescription)
            }
        }
    }
    
    @MainActor
    func reloadCurrentMode(ctx: ModelContext, resetFilters: Bool = false) async {
        let sid = sessionId(for: activeMode)

        await loadFromLocal(
            ctx: ctx,
            sessionId: sid,
            mode: activeMode,
            shouldResetFilters: resetFilters
        )
    }
    
    private func setError(_ message: String) {
      
        self.state = .error(message)
    }

    /// Sort tạm khi vừa load (nếu chưa bấm Done). Mặc định ưu tiên LOWEST_PRICE nếu có.
    private func sortForLoad(_ list: [FlightItem]) -> [FlightItem] {
        return list
       
    }

    /// Parse "64.7900" -> 64.79
    private func parsePriceString(_ s: String?) -> Double? {
        guard let s = s else { return nil }
        return Double(s.trimmingCharacters(in: .whitespacesAndNewlines))
    }

    // --- PRICE TEXT HELPERS ---

    private func priceText(_ cheapest: String?, _ currency: String?) -> String? {
        guard let cur = currency, !cur.isEmpty, let v = parsePriceString(cheapest) else { return nil }
        return PriceUtils.formatPrice(currencyCode: cur, amount: v)
    }

    private func priceText(_ cheapest: Double?, _ currency: String?) -> String? {
        guard let cur = currency, !cur.isEmpty, let v = cheapest else { return nil }
        return PriceUtils.formatPrice(currencyCode: cur, amount: v)
    }

    private func anyNumberToDouble(_ any: Any?) -> Double? {
        if let d = any as? Double { return d }
        if let s = any as? String { return parsePriceString(s) }
        if let i = any as? Int { return Double(i) }
        return nil
    }
    
    /// Đổ filter & sort options từ backend -> UI state + set baseline
    private func rebuildFilterAndSortOptions(from session: SDSearchSession,mode: FlightSessionMode) {
        // ===== Sort =====
        // FIX: UI dùng title cố định, chỉ dùng API để lấy code (nếu có)
        let serverCodes = Set(session.sortInfos.map { $0.code })

        var titles: [String] = []
        var mapping: [String: String] = [:]
        
        // FIX: reset vào chưa chọn:
        // Dùng defaultSortDisplay để cố định thứ tự UI
        for pair in defaultSortDisplay {
            // Nếu API có trả list code thì có thể filter theo, còn nếu không thì show full 6 option
            if serverCodes.isEmpty || serverCodes.contains(pair.code) {
                titles.append(pair.title)
                mapping[pair.title] = pair.code
            }
        }

        // Nếu vì lý do gì đó titles rỗng → fallback full 6 option
        if titles.isEmpty {
            titles = defaultSortDisplay.map { $0.title }
            mapping = Dictionary(
                uniqueKeysWithValues: defaultSortDisplay.map { ($0.title, $0.code) }
            )
        }

        self.sortOptions = titles
        self.sortCodeByTitle = mapping

        // FIX: default luôn ưu tiên "Lowest price" nếu có, không phụ thuộc API nữa
//        if !titles.contains(selectedSort) {
//            if let lowest = titles.first(where: { $0 == "Lowest price" }) {
//                selectedSort = lowest
//            } else {
//                selectedSort = titles.first ?? "Lowest price"
//            }
//        }
        let defaultSortValue: String

        if let lowest = titles.first(where: { $0 == "Lowest price" }) {
            defaultSortValue = lowest
        } else {
            defaultSortValue = titles.first ?? "Lowest price"
        }
        // ✅ FIX
        if mode == .depart {

            if !titles.contains(departFilterState.selectedSort) {
                departFilterState.selectedSort = defaultSortValue
            }

        } else {

            if !titles.contains(returnFilterState.selectedSort) {
                returnFilterState.selectedSort = defaultSortValue
            }
        }

        // ===== Filter ===== (GIỮ NGUYÊN TỪ ĐÂY TRỞ XUỐNG)
        if let fi = session.filterInfo {
            // Stops
            if !fi.stops.isEmpty {
                let built: [FilterOption] = fi.stops.compactMap { st in
                    let id = (st.code ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
                    guard !id.isEmpty else { return nil }
                    let label = (st.name ?? id).trimmingCharacters(in: .whitespacesAndNewlines)
                    let right: String?
                    if let pStr = st.cheapestPrice as? String { right = priceText(pStr, st.currency) }
                    else if let pDbl = st.cheapestPrice as? Double { right = priceText(pDbl, st.currency) }
                    else if let pInt = st.cheapestPrice as? Int { right = priceText(Double(pInt), st.currency) }
                    else { right = nil }
                    
                    // Fix New: numeric value để sort theo giá
                    let cheapestValue = anyNumberToDouble(st.cheapestPrice)
                    
                    return FilterOption(
                                   id: id,
                                   label: label,
                                   rightLabel: right,
                                   cheapestValue: cheapestValue  // Fix New
                               )
                    
                    
                }

                    .sorted { lhs, rhs in
                               // Fix New: sort stops theo lowest price → highest price
                               let l = lhs.cheapestValue ?? .infinity
                               let r = rhs.cheapestValue ?? .infinity
                               if l == r {
                                   // tie-break: label cho đẹp UI, nhưng không còn “alphabet trước”
                                   return lhs.label < rhs.label
                               }
                               return l < r
                           }
                           
                          // self.stopsOptions = built
                if mode == .depart {
                    self.departStopsOptions = built
                } else {
                    self.returnStopsOptions = built
                }
                
            } else {
//                self.stopsOptions = [
//                    .init(id: "Direct",  label: "Direct",  rightLabel: nil),
//                    .init(id: "OneStop", label: "1 stop",  rightLabel: nil)
//                ]
                let fallback: [FilterOption] = [
                    .init(id: "Direct",  label: "Direct",  rightLabel: nil),
                    .init(id: "OneStop", label: "1 stop",  rightLabel: nil)
                ]

                if mode == .depart {
                    self.departStopsOptions = fallback
                } else {
                    self.returnStopsOptions = fallback
                }
            }

            // Airlines
            if !fi.airlines.isEmpty {
                let built: [FilterOption] = fi.airlines.compactMap { a in
                    let code = (a.code ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
                    guard !code.isEmpty else { return nil }
                    let name = (a.name ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
                    
                    let displayName = name.isEmpty ? code : name
                    
                    let right: String?
                    if let pStr = a.cheapestPrice as? String { right = priceText(pStr, a.currency) }
                    else if let pDbl = a.cheapestPrice as? Double { right = priceText(pDbl, a.currency) }
                    else if let pInt = a.cheapestPrice as? Int { right = priceText(Double(pInt), a.currency) }
                    else { right = nil }
                    
                    // Fix New: numeric value cho sort theo giá
                    let cheapestValue = anyNumberToDouble(a.cheapestPrice)
                    
                    return FilterOption(
                              id: code,
                              label: displayName,
                              rightLabel: right,
                              cheapestValue: cheapestValue   // Fix New
                          )
                    
                }
                    .sorted { lhs, rhs in
                            // Fix New: Airlines sort theo lowest price → highest price
                            let l = lhs.cheapestValue ?? .infinity
                            let r = rhs.cheapestValue ?? .infinity
                            if l == r {
                                // tie-break: label cho dễ nhìn, KHÔNG còn logic alphabet-first nữa
                                return lhs.label < rhs.label
                            }
                            return l < r
                        }
                
               // self.airlinesOptions = built
                // test-3
                if mode == .depart {
                    self.departAirlinesOptions = built
                } else {
                    self.returnAirlinesOptions = built
                }
               
                
            } else {
                var seen = Set<String>(); var items: [FilterOption] = []
                for f in session.flights {
                    let code = f.airlineCode
                    guard !code.isEmpty, seen.insert(code).inserted else { continue }
                    let name = f.airlineName.trimmingCharacters(in: .whitespacesAndNewlines)
                    items.append(.init(id: code, label: name.isEmpty ? code : name, rightLabel: nil))
                }
                //self.airlinesOptions = items.sorted(by: { $0.label < $1.label })
                let sorted = items.sorted(by: { $0.label < $1.label })

                if mode == .depart {
                    self.departAirlinesOptions = sorted
                } else {
                    self.returnAirlinesOptions = sorted
                }
            }

            // Baseline Duration/Budget từ API
            let durMinH = Double(fi.durationMin) / 60.0
            let durMaxH = Double(fi.durationMax) / 60.0

            let bMin = anyNumberToDouble(fi.budgetMin) ?? 0
            let bMax = anyNumberToDouble(fi.budgetMax) ?? max(bMin, 1000)
            
            print("ACTIVEMODE BUILDER:",activeMode)
            updateDefaultBounds(
                for: mode,
                durationMin: floor(min(durMinH, durMaxH)),
                durationMax: ceil(max(durMinH, durMaxH)),
                budgetMin: min(bMin, bMax),
                budgetMax: max(bMin, bMax)
            )
            

        } else {
            // Fallback nếu thiếu filterInfo
            var seen = Set<String>(); var items: [FilterOption] = []
            for f in session.flights {
                let code = f.airlineCode
                guard !code.isEmpty, seen.insert(code).inserted else { continue }
                let name = f.airlineName.trimmingCharacters(in: .whitespacesAndNewlines)
                items.append(.init(id: code, label: name.isEmpty ? code : name, rightLabel: nil))
            }
           // self.airlinesOptions = items.sorted(by: { $0.label < $1.label })
            let sorted = items.sorted(by: { $0.label < $1.label })

            if mode == .depart {
                self.departAirlinesOptions = sorted
            } else {
                self.returnAirlinesOptions = sorted
            }
            
            let fallback: [FilterOption] = [
                .init(id: "Direct",  label: "Direct",  rightLabel: nil),
                .init(id: "OneStop", label: "1 stop",  rightLabel: nil)
            ]

            if mode == .depart {
                self.departStopsOptions = fallback
            } else {
                self.returnStopsOptions = fallback
            }
//            durationLowerBound = 0
//            durationUpperBound = 24
//            defaultDurationMin = 0
//            defaultDurationMax = 24
//
//            budgetLowerBound = 0
//            budgetUpperBound = 1000
//            defaultBudgetMin = 0
//            defaultBudgetMax = 1000
            // ✅ FIX
            updateDefaultBounds(
                for: mode,
                durationMin: 0,
                durationMax: 24,
                budgetMin: 0,
                budgetMax: 1000
            )
            
        }
        objectWillChange.send()
    }
    
    private func updateDefaultBounds(
        for mode: FlightSessionMode,
        durationMin: Double,
        durationMax: Double,
        budgetMin: Double,
        budgetMax: Double
    ) {
        print("MODE UpdateDefaultBounds:",mode)

        if mode == .depart {

            departFilterState.defaultDurationMin = durationMin
            departFilterState.defaultDurationMax = durationMax

            departFilterState.defaultBudgetMin = budgetMin
            departFilterState.defaultBudgetMax = budgetMax

        } else {

            returnFilterState.defaultDurationMin = durationMin
            returnFilterState.defaultDurationMax = durationMax

            returnFilterState.defaultBudgetMin = budgetMin
            returnFilterState.defaultBudgetMax = budgetMax
        }
    }
    
    private func resetFilters_(for mode: FlightSessionMode) {

        print("ResetFilters_:",mode)
        
        if mode == .depart {

            departFilterState.selectedStops.removeAll()
            departFilterState.selectedAirlines.removeAll()
            departFilterState.selectedDepartureTimeIDs.removeAll()
            departFilterState.selectedArrivalTimeIDs.removeAll()

            departFilterState.selectedSort = "Lowest price"

            departFilterState.durationMin = departFilterState.defaultDurationMin
            departFilterState.durationMax = departFilterState.defaultDurationMax

            departFilterState.budgetMin = departFilterState.defaultBudgetMin
            departFilterState.budgetMax = departFilterState.defaultBudgetMax

        } else {

            returnFilterState.selectedStops.removeAll()
            returnFilterState.selectedAirlines.removeAll()
            returnFilterState.selectedDepartureTimeIDs.removeAll()
            returnFilterState.selectedArrivalTimeIDs.removeAll()

            returnFilterState.selectedSort = "Lowest price"

            returnFilterState.durationMin = returnFilterState.defaultDurationMin
            returnFilterState.durationMax = returnFilterState.defaultDurationMax

            returnFilterState.budgetMin = returnFilterState.defaultBudgetMin
            returnFilterState.budgetMax = returnFilterState.defaultBudgetMax
        }

        isStopsExpanded = true
        isAirlinesExpanded = false
        isFlyingTimeExpanded = true
        isDurationExpanded = true
        isBudgetExpanded = true
        objectWillChange.send()
    }
    
    @MainActor
    private func clearSessionData(for mode: FlightSessionMode) {

        if mode == .depart {

            departFlights.removeAll()
            departCheapest.removeAll()

            departStopsOptions.removeAll()
            departAirlinesOptions.removeAll()

            departFilterState = FlightFilterState()

            departSessionId = nil
            departFlightSessionId = nil

        } else {

            returnFlights.removeAll()
            returnCheapest.removeAll()

            returnStopsOptions.removeAll()
            returnAirlinesOptions.removeAll()

            returnFilterState = FlightFilterState()

            returnSessionId = nil
            returnFlightSessionId = nil
        }

        objectWillChange.send()
    }
    
    @MainActor
    func openDetails(for item: FlightItem, overrideFlightId: String? = nil) {
        // 1) Hủy mọi task chi tiết/price/fare đang chạy (nếu có)
        detailsTask?.cancel()
        priceTask?.cancel()
        fareTask?.cancel()

        // 2) Chọn item mới + reset UI state
        selectedDetailFlightItem = item
        detailsError = nil
        detailSegments = []
        isLoadingDetails = true
        activeSheet = .details

        // 3) Gắn key theo item; reset cache các tab phụ
        let key = makeKey(for: item)
        detailsLastKey = key
        priceLastKey = nil
        fareLastKey  = nil
        isLoadingPrice = false; priceError = nil; priceItems = []; priceTotalText = ""
        isLoadingFare  = false; fareError  = nil; fareItems  = []
        
        // ✅ Chọn flightId thực sự dùng cho API
        let resolvedFlightId = (overrideFlightId?.trimmingCharacters(in: .whitespacesAndNewlines)).flatMap { $0.isEmpty ? nil : $0 } ?? item.flightId
        self.detailsFlightId = resolvedFlightId

        // 4) Gọi API chi tiết theo đúng tham số của item
        detailsTask = Task {
            do {
                let segments = try await fetchDetailsUC.execute(

                    flightId: resolvedFlightId,              // 👈 DÙNG flightId đã resolve
                    searchId: item.searchId,
                    itineraryType: item.itineraryType
                    
                )
                await MainActor.run {
                    // chỉ áp dụng nếu vẫn đang xem đúng item
                    if self.detailsLastKey == key {
                        self.detailSegments = segments
                    }
                    self.isLoadingDetails = false
                    // sau khi xong chi tiết → chốt key cho 2 tab phụ
                    self.priceLastKey = key
                    self.fareLastKey  = key
                }
            } catch {
                await MainActor.run {
                    if self.detailsLastKey == key {
                        self.detailsError = error.localizedDescription
                    }
                    self.isLoadingDetails = false
                    self.priceLastKey = key
                    self.fareLastKey  = key
                }
            }
        }
    }
// test-3
    @MainActor
    func setActiveMode(_ mode: FlightSessionMode) {
        activeMode = mode
    }
   
    
    @MainActor
    func loadPriceDetailsIfNeeded() {
        guard !isLoadingPrice else { return }
        guard let item = selectedDetailFlightItem else { return }

        let key = makeKey(for: item)

        // Nếu khác item trước đó → clear cache của tab Price
        if priceLastKey != key {
            priceItems = []
            priceTotalText = ""
            priceError = nil
            priceLastKey = key
        }
        // Có cache hợp lệ cho đúng key → không gọi lại
        if !priceItems.isEmpty && !priceTotalText.isEmpty { return }

        // Hủy task cũ (nếu user chuyển item/tab nhanh)
        priceTask?.cancel()
        isLoadingPrice = true
        priceError = nil
        priceItems = []
        priceTotalText = ""
        // ✅ lấy id đã resolve ở openDetails, fallback nếu cần
        let fid = detailsFlightId
            ?? selectedDepartTicket?.id
            ?? selectedReturnTicket?.id
            ?? item.flightId
        priceTask = Task {
            do {
                let payload = try await fetchPriceUC.execute(

                    flightId: fid,
                    searchId: item.searchId,
                    itineraryType: item.itineraryType
                    
                )
                await MainActor.run {
                    if self.priceLastKey == key {
                        self.priceItems = payload.items
                        self.priceTotalText = payload.totalText
                    }
                    self.isLoadingPrice = false
                }
            } catch {
                await MainActor.run {
                    if self.priceLastKey == key {
                        self.priceError = error.localizedDescription
                    }
                    self.isLoadingPrice = false
                }
            }
        }
    }

    @MainActor
    func loadFareRulesIfNeeded(force: Bool = false) {
        guard let item = selectedDetailFlightItem else { return }

        let key = makeKey(for: item)

        if fareLastKey != key {
            fareItems = []
            fareError = nil
            fareLastKey = key
        }

        if !force, !fareItems.isEmpty { return }
        if isLoadingFare { return }

        // Hủy task cũ
        fareTask?.cancel()

        isLoadingFare = true
        fareError = nil
        fareItems = []
        
        // ✅ dùng cùng id
           let fid = detailsFlightId
               ?? selectedDepartTicket?.id
               ?? selectedReturnTicket?.id
               ?? item.flightId
        

        fareTask = Task {
            do {
                let items = try await fetchFareUC.execute(

                    flightId: fid,
                    searchId: item.searchId.trimmingCharacters(in: .whitespacesAndNewlines),
                    itineraryType: item.itineraryType
                    
                )
                await MainActor.run {
                    if self.fareLastKey == key {
                        self.fareItems = items
                    }
                    self.isLoadingFare = false
                }
            } catch {
                await MainActor.run {
                    if self.fareLastKey == key {
                        self.fareError = error.localizedDescription
                    }
                    self.isLoadingFare = false
                }
            }
        }
    }
    
    @MainActor
    func clearReturnSession() {

        returnSessionId = nil
        returnFlightSessionId = nil

        returnFlights = []
        returnCheapest = []

        returnFilterState = FlightFilterState()
    }

    // Change Ticket
    
    func selectedCardsForPassenger() -> [SelectedCard] {
        var arr: [SelectedCard] = []
        if let depT = selectedDepartTicket {
            arr.append(.init(card: depT, leg: .depart))
        }
        if let retT = selectedReturnTicket {
            arr.append(.init(card: retT, leg: .return_))
        }
        return arr
    }
    
    func cancelAllDetailTasks() {
        detailsTask?.cancel(); detailsTask = nil
        priceTask?.cancel();   priceTask   = nil
        fareTask?.cancel();    fareTask    = nil
    }

    
    @MainActor
    func prepareForNewSearch(resetSession: Bool ) {
        // 1) Hủy mọi task chi tiết/giá/fare đang chạy
        cancelAllDetailTasks()

        // 2) Reset selection / detail state
        selectedDetailFlightItem = nil
        selectedSummaryFlight = nil
        selectedDepartFlight = nil
        selectedReturnFlight = nil
        selectedDepartTicket = nil
        selectedReturnTicket = nil
        isDepartFlight = true

        detailsError = nil
        priceError = nil
        fareError  = nil
       // selectedSort = "Lowest price"

        priceItems.removeAll(keepingCapacity: false)
        fareItems.removeAll(keepingCapacity: false)
        //3
        departFlights.removeAll()
        departCheapest.removeAll()

        returnFlights.removeAll()
        returnCheapest.removeAll()

        // 4) Reset filter/sort về mặc định từ API  ✅
        resetAll(for: activeMode)

        // 5) Option: reset session id nếu là search hoàn toàn mới ✅
        if resetSession {

                departSessionId = nil
                returnSessionId = nil

                departFlightSessionId = nil
                returnFlightSessionId = nil
            }

        // 6) State UI
        state = .loading
        activeSheet = .none

    }
    
    @MainActor
    func hardResetFilters() {
        selectedStops.removeAll()
        selectedAirlines.removeAll()
        selectedDepartureTimeIDs.removeAll()
        selectedArrivalTimeIDs.removeAll()

        selectedSort = "Lowest price"

        durationMin = defaultDurationMin
        durationMax = defaultDurationMax
        budgetMin = defaultBudgetMin
        budgetMax = defaultBudgetMax

//        departFilterState = FlightFilterState()
//        returnFilterState = FlightFilterState()
    }
    

    @MainActor
    func resetFilters(for mode: FlightSessionMode) {

        if mode == .depart {
            print("CALL RESET DEPART")

            departFilterState.selectedStops.removeAll()
            departFilterState.selectedAirlines.removeAll()
            departFilterState.selectedDepartureTimeIDs.removeAll()
            departFilterState.selectedArrivalTimeIDs.removeAll()

            departFilterState.durationMin = departFilterState.defaultDurationMin
            departFilterState.durationMax = departFilterState.defaultDurationMax

            departFilterState.budgetMin = departFilterState.defaultBudgetMin
            departFilterState.budgetMax = departFilterState.defaultBudgetMax

            departFilterState.selectedSort = "Lowest price"

        } else {
            print("CALL RESET RETURN")

            returnFilterState.selectedStops.removeAll()
            returnFilterState.selectedAirlines.removeAll()
            returnFilterState.selectedDepartureTimeIDs.removeAll()
            returnFilterState.selectedArrivalTimeIDs.removeAll()

            returnFilterState.durationMin = returnFilterState.defaultDurationMin
            returnFilterState.durationMax = returnFilterState.defaultDurationMax

            returnFilterState.budgetMin = returnFilterState.defaultBudgetMin
            returnFilterState.budgetMax = returnFilterState.defaultBudgetMax

            returnFilterState.selectedSort = "Lowest price"
        }

        objectWillChange.send()
    }
    

    
    //SORT
    // ✅ NEW: sort logic thuần theo SDFlight & FlightSort
    private func sort(_ list: [SDFlight], by sort: FlightSort) -> [SDFlight] {
        switch sort {
        case .lowestPrice:
            // Lowest price => theo avgPrice nếu có, fallback totalPrice
            return list.sorted { lhs, rhs in
                let l = lhs.avgPrice ?? lhs.totalPrice
                let r = rhs.avgPrice ?? rhs.totalPrice
                if l == r {
                    // tie-break: sớm hơn về thời gian đi
                    return lhs.depart < rhs.depart
                }
                return l < r
            }

//        case .fastest:
//            // Fastest => totalDuration tăng dần
//            return list.sorted { lhs, rhs in
//                if lhs.totalDuration == rhs.totalDuration {
//                    // tie-break: giá rẻ hơn đứng trước
//                    let l = lhs.avgPrice ?? lhs.totalPrice
//                    let r = rhs.avgPrice ?? rhs.totalPrice
//                    return l < r
//                }
//                return lhs.totalDuration < rhs.totalDuration
//            }
        case .fastest:
            // 1. Duration ASC
            // 2. Price ASC
            // 3. Departure ASC
            // 4. Airline Name ASC (Alphabet)

            return list.sorted { lhs, rhs in

                // 1️⃣ Duration
                if lhs.totalDuration != rhs.totalDuration {
                    return lhs.totalDuration < rhs.totalDuration
                }

                // 2️⃣ Price
                let lPrice = lhs.avgPrice ?? lhs.totalPrice
                let rPrice = rhs.avgPrice ?? rhs.totalPrice

                if lPrice != rPrice {
                    return lPrice < rPrice
                }

                // 3️⃣ Departure time
                if lhs.depart != rhs.depart {
                    return lhs.depart < rhs.depart
                }

                // 4️⃣ Airline name alphabet
                return lhs.airlineName.localizedCaseInsensitiveCompare(rhs.airlineName) == .orderedAscending
            }

        case .earliestDep:
            // Earliest departure => depart tăng dần
            return list.sorted { lhs, rhs in
                if lhs.depart == rhs.depart {
                    let l = lhs.avgPrice ?? lhs.totalPrice
                    let r = rhs.avgPrice ?? rhs.totalPrice
                    return l < r
                }
                return lhs.depart < rhs.depart
            }

        case .latestDep:
            // Latest departure => depart giảm dần
            return list.sorted { lhs, rhs in
                if lhs.depart == rhs.depart {
                    let l = lhs.avgPrice ?? lhs.totalPrice
                    let r = rhs.avgPrice ?? rhs.totalPrice
                    return l < r
                }
                return lhs.depart > rhs.depart
            }

        case .earliestArr:
            // Earliest arrival => arrive tăng dần
            return list.sorted { lhs, rhs in
                if lhs.arrive == rhs.arrive {
                    let l = lhs.avgPrice ?? lhs.totalPrice
                    let r = rhs.avgPrice ?? rhs.totalPrice
                    return l < r
                }
                return lhs.arrive < rhs.arrive
            }

        case .latestArr:
            // Latest arrival => arrive giảm dần
            return list.sorted { lhs, rhs in
                if lhs.arrive == rhs.arrive {
                    let l = lhs.avgPrice ?? lhs.totalPrice
                    let r = rhs.avgPrice ?? rhs.totalPrice
                    return l < r
                }
                return lhs.arrive > rhs.arrive
            }
        }
    }
    
    private func formatDuration(_ hours: Double) -> String {
        let totalMinutes = Int((hours * 60).rounded()) // 👈 quan trọng

        let h = totalMinutes / 60
        let m = totalMinutes % 60

        if m == 0 {
            return "\(h)h"
        }
        return "\(h)h \(m)m"
    }

}

extension SelectFlightViewModel {

    /// Tổng tiền cuối cùng (one-way / round-trip)
    var finalTotalPrice: Double? {

        switch tripType {

        case .oneWay:
            return selectedDepartTicket?.totalPrice

        case .roundTrip:
            guard let depart = selectedDepartTicket else { return nil }

            let departPrice = depart.totalPrice ?? 0

            // Chưa chọn return → preview
            guard let returnTicket = selectedReturnTicket else {
                return departPrice
            }

            let returnPrice = returnTicket.totalPrice ?? 0
            return departPrice + returnPrice
        }
    }
}

extension SelectFlightViewModel {

    /// Restore selected tickets từ PassengerInfoViewModel nếu nil (sau khi app bị kill)
    @MainActor
    func restoreSelectedTicketsIfNeeded(passengerVM: PassengerInfoViewModel) {
        // Nếu đã có selection → không cần restore
        if selectedDepartTicket != nil && selectedReturnTicket != nil { return }

        // Lấy depart ticket từ PassengerInfoViewModel (API / cache)
        if selectedDepartTicket == nil, let savedDepart = passengerVM.selectedDepartTicket {
            selectedDepartTicket = savedDepart
        }

        // Lấy return ticket từ PassengerInfoViewModel (API / cache)
        if selectedReturnTicket == nil, let savedReturn = passengerVM.selectedReturnTicket {
            selectedReturnTicket = savedReturn
        }
    }
}

struct FlightFilterState {
    var selectedStops: Set<String> = []
    var selectedAirlines: Set<String> = []
    var selectedDepartureTimeIDs: Set<String> = []
    var selectedArrivalTimeIDs: Set<String> = []
    var durationMin: Double = 0
    var durationMax: Double = 0
    var defaultDurationMin: Double = 0
    var defaultDurationMax: Double = 0
    var budgetMin: Double = 0
    var budgetMax: Double = 0
    var defaultBudgetMin: Double = 0
    var defaultBudgetMax: Double = 0
    
    var selectedSort: String = "Lowest price"
}
