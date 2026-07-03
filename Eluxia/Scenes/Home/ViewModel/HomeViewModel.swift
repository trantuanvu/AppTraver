

// HomeViewModel.swift
import Foundation
import SwiftUI
import SwiftData

enum TripType { case oneWay, roundTrip }
enum FlightSearchTopState { case idle, loading, results, empty, error(String) }

final class HomeViewModel: ObservableObject {

    // MARK: Traveler
    @Published var adults = 1
    @Published var children = 0
    @Published var infants = 0
    @Published var cabinClass = "Economy"
    @Published var cabinClassCode: String = "Y"
    @Published var showTravelerSheet = false
   // var travelerText: String { "\(adults) Adult, \(children) Child, \(infants) Infant" }
    var travelerText: String {
        let total = adults + children + infants
        return "\(total) Passenger(s)"
    }
    
    @Published var directFlightsOnly: Bool = true
    var shouldReloadDepartOnAppear: Bool = false
    
    // MARK: Segments
    @Published var flights: [FlightSegment] = [
        .init(fromCode: "Origin", fromCity: "Select a city",
              toCode: "Destination", toCity: "Select a city", departDate: Date()),
        .init(fromCode: "Origin", fromCity: "Select a city",
              toCode: "Destination", toCity: "Select a city",
              departDate: Calendar.current.date(byAdding: .day, value: 1, to: Date())!)
    ]

    @Published var tripType: TripType = .oneWay
    @Published var selectedSegmentIndex: Int = 0
  //  @Published var departDate: Date = Date()
    @Published var departDate: Date = Date() {
        didSet {
            adjustReturnDate()
        }
    }

    func adjustReturnDate() {
        let minReturn = Calendar.current.date(byAdding: .day, value: 2, to: departDate)!

        if returnDate == nil || returnDate! < minReturn {
            returnDate = minReturn
        }
    }
    
    @Published var returnDate: Date? =
    Calendar.current.date(byAdding: .day, value: 2, to: Date())
    @Published var selectedDepartFlight: FlightItem? = nil

    var isRoundTripReturn: Bool { tripType == .roundTrip && selectedSegmentIndex == 1 }

    // MARK: History
    @Published var recentHistory: [RecentSearch] = []
    @Published var historyState: AuthState = .idle
    @Published var historyErrorMessage: String? = nil
    private let getFlightHistoryUC: GetFlightSearchHistoryUseCase

    // MARK: Search state
    @Published var isSearching = false
    @Published var searchErrorMessage: String? = nil
    @Published var currentSessionId: String? = nil
    @Published var lastSearchHasResults: Bool? = nil

    // MARK: Expiry (🆕)
    @Published var expiryAt: Date? = nil
    @Published var showSessionExpiredPopup: Bool = false
    private var expiryTimer: Timer?
    @Published var isSelectFlightVisible: Bool = false
    // ✅ NEW: Validation popup state gom về ViewModel
    struct ValidationState {
          var isShown: Bool
          var message: String
          static let hidden = ValidationState(isShown: false, message: "")
      }
      @Published var validation: ValidationState = .hidden
    @Published var shouldReloadSelectFlightAfterError: Bool = false
    @Published var selectFlightVM: SelectFlightViewModel?
    @Published var returnSessionId: String? = nil
    
     func cancelExpiryWatcher() {
           expiryTimer?.invalidate()
           expiryTimer = nil
       }
    /// Gọi ở đầu mỗi search/refresh để tránh state cũ bám theo
 func beginNewSearchReset() {
        cancelExpiryWatcher()
        showSessionExpiredPopup = false
        expiryAt = nil
        currentSessionId = nil
    }

    // Derived top state
    var topState: FlightSearchTopState {
        if isSearching { return .loading }
        if let msg = searchErrorMessage { return .error(msg) }
        if let has = lastSearchHasResults { return has ? .results : .empty }
        return .idle
    }

    init(flightHistoryRepo: FlightSearchHistoryRepository = FlightSearchHistoryRepositoryImpl()) {
        self.getFlightHistoryUC = GetFlightSearchHistoryUseCase(repo: flightHistoryRepo)
    }
    
    var displayDate: Date {
        if tripType == .roundTrip && selectedSegmentIndex == 1 {
            return returnDate ?? departDate
        }
        return departDate
    }

    var displayDateText: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "dd MMM"
        return formatter.string(from: displayDate)
    }

    var passengerCount: Int {
        adults + children + infants
    }

    // MARK: History
    func loadFlightSearchHistory(limit: Int = 3) async {
        historyState = .loading
        historyErrorMessage = nil
        do {
            let list = try await getFlightHistoryUC.execute(limit: limit)
            let dedup = list.uniqued { "\($0.fromCode)|\($0.fromCity)|\($0.toCode)|\($0.toCity)" }
            recentHistory = Array(dedup.prefix(limit))
            historyState = .success
        } catch {
            historyErrorMessage = error.localizedDescription
            recentHistory = []
            historyState = .error(historyErrorMessage ?? "Error")
        }
    }

    func clearHistoryUI() { recentHistory.removeAll() }

    func addHistoryUI(_ item: RecentSearch, limit: Int = 3) {
        recentHistory.removeAll {
            $0.fromCode == item.fromCode && $0.fromCity == item.fromCity &&
            $0.toCode   == item.toCode   && $0.toCity   == item.toCity
        }
        recentHistory.insert(item, at: 0)
        if recentHistory.count > limit { recentHistory = Array(recentHistory.prefix(limit)) }
    }

    // MARK: Mutations

    func updateTraveler(adults: Int, children: Int, infants: Int, cabinText: String, cabinCode: String) {
           self.adults = adults
           self.children = children
           self.infants = infants
           self.cabinClass = cabinText
           self.cabinClassCode = cabinCode
       }
    func swapLocations(for segment: FlightSegment) {
        guard let idx = flights.firstIndex(of: segment) else { return }
        var f = flights[idx]; swap(&f.fromCode, &f.toCode); swap(&f.fromCity, &f.toCity); flights[idx] = f
    }
    func updateDepartDate(for segment: FlightSegment, newDate: Date) {
        guard let idx = flights.firstIndex(of: segment) else { return }
        flights[idx].departDate = newDate
    }

    // MARK: Format
    func formattedDate(_ date: Date, format: String = "dd MMM yyyy") -> String {
        let f = DateFormatter(); f.dateFormat = format; return f.string(from: date)
    }
    func formattedDay(_ date: Date) -> String { formattedDate(date, format: "EEEE") }

    // MARK: Validate cho alert trước khi search
    func searchValidationMessage() -> String? {
        guard let first = flights.first else { return "Please select your route." }
        let invalidFrom = (first.fromCode == "Origin" || first.fromCity == "Select a city")
        let invalidTo   = (first.toCode   == "Destination" || first.toCity   == "Select a city")
        if invalidFrom { return "Please choose your origin." }
        if invalidTo   { return "Please choose your destination." }
        if first.fromCode == first.toCode { return "Departure and Arrival city must be different" }
        if adults <= 0 { return "At least one adult is required." }
        return nil
    }
    
    // ✅ NEW: Điều khiển popup (gom dùng chung)
    func showValidation(_ message: String) {
        withAnimation { validation = .init(isShown: true, message: message) }
    }
    func hideValidation() {
        withAnimation { validation = .hidden }
    }
    // ✅ END NEW

    // MARK: Search (ONE entry point)
  
    @MainActor
    func searchFlights(ctx: ModelContext,
                       useCase: SearchFlightsUseCase = SearchFlightsUseCase()) async {
        guard !isSearching else { return }
        beginNewSearchReset()          // ✅ QUAN TRỌNG

        isSearching = true
        searchErrorMessage = nil
        lastSearchHasResults = nil

        do {
            let sessionId = try await useCase.execute(from: self, ctx: ctx)
            currentSessionId = sessionId
            lastSearchHasResults = try hasFlightsInSession(sessionId, ctx: ctx)
            expiryAt = try fetchExpiry(of: sessionId, ctx: ctx)
            // ❌ KHÔNG schedule timer ở Home nữa
        } catch {
            searchErrorMessage = error.localizedDescription
            lastSearchHasResults = false
        }
        isSearching = false
    }
    /// Refresh trả về Bool để UI biết có đóng sheet không
    @MainActor
    func refreshSearch(ctx: ModelContext,
                       useCase: SearchFlightsUseCase = SearchFlightsUseCase()) async -> Bool {
        beginNewSearchReset()          // ✅ QUAN TRỌNG
        isSearching = true
        searchErrorMessage = nil
        lastSearchHasResults = nil

        do {
            let sessionId = try await useCase.execute(from: self, ctx: ctx)
            currentSessionId = sessionId
            lastSearchHasResults = try hasFlightsInSession(sessionId, ctx: ctx)
            expiryAt = try fetchExpiry(of: sessionId, ctx: ctx)
            isSearching = false
            return true
        } catch {
            searchErrorMessage = error.localizedDescription
            lastSearchHasResults = false
            isSearching = false
            return false
        }
    }
    
    //RETURN
    
    
    @MainActor
    func searchReturnFlight(
        ctx: ModelContext,
        useCase: SearchReturnFlightUseCase = SearchReturnFlightUseCase()
    ) async -> Bool {

        guard let departFlight = selectedDepartFlight else { return false }
        guard let returnDateString = formattedReturnDate(returnDate) else { return false }

        isSearching = true
        searchErrorMessage = nil

        do {
            let data = try await useCase.execute(
                searchId: departFlight.searchId,
                outboundFlightId: departFlight.flightId,
                returnDateString: returnDateString
            )

            // Save local
            let session = try FlightLocalRepositoryImpl()
                .save(data: data, from: self, ctx: ctx)

            self.returnSessionId = session.searchId
            isSearching = false
            return true

        } catch {
            isSearching = false
            searchErrorMessage = error.localizedDescription
            return false
        }
    }


    // Helper: format date backend yêu cầu
    // Helper: format return date backend yêu cầu full wall-clock
    private func formattedReturnDate(_ date: Date?) -> String? {
        guard let date = date else { return nil }
        
        // Local calendar & formatter
        let cal = Calendar(identifier: .gregorian)
        let df = DateFormatter()
        df.calendar = cal
        df.timeZone = .current
        df.locale = Locale(identifier: "en_US_POSIX")
        df.dateFormat = "yyyy-MM-dd'T'HH:mm:ss"   // Full wall-clock
        
        // Nếu muốn returnDate lúc chọn -> midnight 00:00:00
        let startOfDay = cal.startOfDay(for: date)
        return df.string(from: startOfDay)
    }

    // END
    
    
    // MARK: Expiry helpers
    // MARK: - Expiry helpers (in-memory, không dùng #Predicate)
    private func fetchExpiry(of sessionId: String, ctx: ModelContext) throws -> Date? {
        // SDSearchSession có field expAt (đã set khi save)
        let sessions = try ctx.fetch(FetchDescriptor<SDSearchSession>())
        return sessions.first(where: { $0.searchId == sessionId })?.expAt
    }

    private func hasFlightsInSession(_ sessionId: String, ctx: ModelContext) throws -> Bool {
        let sessions = try ctx.fetch(FetchDescriptor<SDSearchSession>())
        if let ses = sessions.first(where: { $0.searchId == sessionId }) {
            return !ses.flights.isEmpty
        }
        return false
    }

    // ✅ tiện dùng ở màn con (fire & forget)
        @MainActor
        func manualRefresh(ctx: ModelContext,
                           useCase: SearchFlightsUseCase = SearchFlightsUseCase()) {
            cancelExpiryWatcher()
            showSessionExpiredPopup = false
            expiryAt = nil
            Task { await searchFlights(ctx: ctx, useCase: useCase) }
        }
    

    // HomeViewModel.swift

    /// Gọi từ SelectFlightView.onAppear (sau khi đã có expiryAt)
    /// Gọi khi đang ở SelectFlight (isSelectFlightVisible == true) và đã có expiryAt
    @MainActor
    func scheduleExpiryWatcherForSelectScreen() {
        cancelExpiryWatcher()
        guard isSelectFlightVisible, let exp = expiryAt else { return }

        let watchedSessionId = currentSessionId
        let fireIn = exp.timeIntervalSinceNow
        let delay = max(0.4, fireIn) // tránh bắn ngay khi vừa push view

        expiryTimer = Timer.scheduledTimer(withTimeInterval: delay, repeats: false) { [weak self] _ in
            Task { @MainActor in
                guard let self = self else { return }
                // chỉ bật sheet khi vẫn đúng màn/session và không đang searching
                guard self.isSelectFlightVisible,
                      self.currentSessionId == watchedSessionId,
                      self.isSearching == false else { return }
                self.showSessionExpiredPopup = true
            }
        }
        if let t = expiryTimer { RunLoop.main.add(t, forMode: .common) }
    }
    
   
    deinit { expiryTimer?.invalidate(); expiryTimer = nil }
    
}
