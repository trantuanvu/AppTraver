

import Foundation

enum AirportSearchState: Equatable {
    case idle
    case loading
    case success
    case error(String)
}


@MainActor
final class AirportSearchViewModel: ObservableObject {
    @Published var airports: [CityAirport] = []
    @Published var state: AirportSearchState = .idle

    private let searchUseCase: SearchAirportsUseCase

    private var debounceTask: Task<Void, Never>?
  //  private var inflightTask: Task<[CityAirport], Error>?

    private var cache: [String: [CityAirport]] = [:]
    private var lastIssuedQuery: String = ""
    
    private var inflightTask: Task<Void, Never>?

    init(searchUseCase: SearchAirportsUseCase = SearchAirportsUseCase()) {
        self.searchUseCase = searchUseCase
    }

    func reset() {
        debounceTask?.cancel()
        inflightTask?.cancel()
        airports = []
        state = .idle
        lastIssuedQuery = ""
    }
   
    
    
    
 //   @MainActor
//    func onSearchTextChanged(_ raw: String) {
//        debounceTask?.cancel()
//        inflightTask?.cancel()
//
//        let normalized = normalizeQuery(raw)
//
//        if normalized.replacingOccurrences(of: " ", with: "").count < 2 {
//            airports = []
//            state = .idle
//            lastIssuedQuery = ""
//            return
//        }
//
//        debounceTask = Task { [weak self] in
//            guard let self else { return }
//
//            try? await Task.sleep(nanoseconds: 280_000_000)
//            guard !Task.isCancelled else { return }
//
//            let query = self.normalizeQuery(raw)
//
//            // Cache
//            if let cached = self.cache[query] {
//                self.airports = cached
//                self.state = .success
//                return
//            }
//
//            if self.airports.isEmpty {
//                self.state = .loading
//            }
//
//            self.lastIssuedQuery = query
//
//            self.inflightTask = Task { [weak self] in
//                guard let self else { return }
//
//                do {
//                    let items = try await self.searchUseCase.execute(searchKey: query)
//                    guard !Task.isCancelled else { return }
//                    guard self.lastIssuedQuery == query else { return }
//
//                    self.cache[query] = items
//                    self.airports = items
//                    self.state = .success
//                } catch is CancellationError {
//                    // ignore
//                } catch {
//                    guard self.lastIssuedQuery == query else { return }
//                    self.airports = []
//                    self.state = .error(error.localizedDescription)
//                }
//            }
//        }
//    }
    
    
    
    @MainActor
    func onSearchTextChanged(_ raw: String) {
        debounceTask?.cancel()
        inflightTask?.cancel()

        let normalized = normalizeQuery(raw)

        if normalized.replacingOccurrences(of: " ", with: "").count < 2 {
            airports = []
            state = .idle
            lastIssuedQuery = ""
            return
        }

        debounceTask = Task { [weak self] in
            guard let self else { return }

            try? await Task.sleep(nanoseconds: 280_000_000) // debounce 280ms
            guard !Task.isCancelled else { return }

            let query = self.normalizeQuery(raw)

            // Cache
            if let cached = self.cache[query] {
                self.airports = cached
                self.state = .success
                return
            }

            if self.airports.isEmpty { self.state = .loading }

            self.lastIssuedQuery = query

            inflightTask = Task { [weak self] in
                guard let self else { return }

                do {
                    let items = try await self.searchUseCase.execute(searchKey: query)
                    guard !Task.isCancelled else { return }
                    guard self.lastIssuedQuery == query else { return }

                    self.cache[query] = items
                    self.airports = items
                    self.state = .success
                } catch is CancellationError {
                    // ignore
                } catch {
                    guard self.lastIssuedQuery == query else { return }
                    self.airports = []
                    self.state = .error(error.localizedDescription)
                }
            }
        }
    }



    @MainActor
    private func searchImmediately(_ query: String) {
        // Cache hit
        if let cached = cache[query] {
            airports = cached
            state = .success
            return
        }

        if airports.isEmpty {
            state = .loading
        }

        inflightTask?.cancel()
        lastIssuedQuery = query

        inflightTask = Task { [weak self] in
            guard let self else { return }

            do {
                let items = try await self.searchUseCase.execute(searchKey: query)
                guard !Task.isCancelled else { return }
                guard self.lastIssuedQuery == query else { return }

                self.cache[query] = items
                self.airports = items
                self.state = .success
            } catch is CancellationError {
                // ignore
            } catch {
                guard self.lastIssuedQuery == query else { return }
                self.airports = []
                self.state = .error(error.localizedDescription)
            }
        }
    }

    private func normalizeQuery(_ raw: String) -> String {
        var s = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        s = s.replacingOccurrences(of: "\\s+", with: " ", options: .regularExpression)
        if s.range(of: #"^[A-Za-z]{3}$"#, options: .regularExpression) != nil {
            s = s.uppercased()
        }
        return s
    }

    deinit {
        debounceTask?.cancel()
        inflightTask?.cancel()
    }
}
