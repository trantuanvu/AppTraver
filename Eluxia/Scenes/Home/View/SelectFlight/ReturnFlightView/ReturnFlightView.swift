

import SwiftUI
import SwiftData

private enum UI {
    static let hInset: CGFloat = 16
    static let colWidth: CGFloat = 380
  //  static let colWidth: CGFloat = min(380, UIScreen.main.bounds.width - 16)
    static let bannerHeight: CGFloat = 242
    static let headerHeight: CGFloat = 148
    static let infoCardHeight: CGFloat = 56
    
    // 🔥 NEW: system spacing chuẩn
    static let headerToCardSpacing: CGFloat = 12
    static let cardToFilterSpacing: CGFloat = 8
}

struct ReturnFlightView: View {
    @EnvironmentObject var bookingRouter: BookingRouter
    @EnvironmentObject var homeVM: HomeViewModel
    @Environment(\.modelContext) private var ctx
    @EnvironmentObject var selectVM: SelectFlightViewModel
    @EnvironmentObject var passengerVM: PassengerInfoViewModel

    var outboundFlight: FlightItem // chuyến đi

    @State private var didLoadOnce = false
    
    // State LA:
    @State private var showLanguageCurrencySheet = false
    @State private var selectedLanguage = "EN"
    @State private var selectedCurrency = "USD"
    @State private var selectedLanguageCode = "en"
    //
    private var hasActiveFilters: Bool {
        selectVM.selectedFilterCount(for: selectVM.activeMode) > 0
    }

    private var bannerTitle: String { "Return Flight" }

    var body: some View {
        ZStack(alignment: .top) {
            Color(hex: "#F7F6FA").ignoresSafeArea()
            
            VStack(spacing: 0) {
                AppHeaderView(
                    title: bannerTitle,
                    height: UI.headerHeight,
                    onBack: {

                        // 🔥 FIX QUAN TRỌNG
            
                           selectVM.activeMode = .depart
                           selectVM.activeSheet = .none
                           homeVM.selectedSegmentIndex = 0
                        // 🔥 ADD THIS
                           homeVM.shouldReloadDepartOnAppear = true
                           bookingRouter.path.removeLast()
                    },
                    onLangTap: {
                        showLanguageCurrencySheet = true
                    }
                )
                .frame(height: UI.headerHeight)
                .clipped()
                .ignoresSafeArea(edges: .top)
                
                
                FlightInfoHeaderCard(
                    isReturn: true,   // 🔥 QUAN TRỌNG NHẤT
                    onTap: {
                        homeVM.selectedSegmentIndex = 0
                        selectVM.openedFromReturnScreen = true
                        homeVM.shouldReloadDepartOnAppear = true
                        // 🔥 ADD FIX
                        selectVM.activeMode = .depart
                       // selectVM.state = .loading
                        selectVM.activeSheet = .changeFlight
                    },
                    onEdit: {
                        homeVM.selectedSegmentIndex = 0
                        selectVM.openedFromReturnScreen = true
                        homeVM.shouldReloadDepartOnAppear = true
                        // 🔥 ADD FIX
                        selectVM.activeMode = .depart
                       // selectVM.state = .loading
                        selectVM.activeSheet = .changeFlight
                    }
                )
      
                .environmentObject(homeVM)
                .frame(height: UI.infoCardHeight)
                .clipped()
               
                FlightFilterBar(
                    isLoading: selectVM.state == .loading
                )
                    .environmentObject(homeVM)
                    .frame(height: 60)
                    .clipped()
            
                // Main content
                Group {
                    switch selectVM.state {
                    case .loading: loadingView()
                    case .empty: emptyStateView()
                    case .error(let msg): errorView(message: msg)
                    case .results: resultsView()
                    }
                }
            }
            .ignoresSafeArea(edges: .top)
        }
        .sheet(isPresented: $showLanguageCurrencySheet) {
            LanguageCurrencyBottomSheetView(
                isPresented: $showLanguageCurrencySheet,
                selectedLanguage: $selectedLanguage,
                selectedCurrency: $selectedCurrency,
                selectedLanguageCode: $selectedLanguageCode
            )
        }
        .navigationBarBackButtonHidden(true)
        .toolbar(.hidden, for: .navigationBar)
        .overlay(bottomSheetsOverlay())
        .task {
            await MainActor.run {
                   selectVM.activeMode = .return
               
               }
            await loadReturnFlights()
        }
    }

    // MARK: - Load Flights
    @MainActor
    private func loadReturnFlights() async {
        selectVM.activeMode = .return
        selectVM.clearMode(.return)// 🔥 thêm
        selectVM.resetFilters(for: .return)
       // selectVM.resetAll()
        
        guard homeVM.tripType == .roundTrip, let _ = homeVM.returnDate else { return }

        guard !didLoadOnce else {
            if let sid = homeVM.returnSessionId {
                selectVM.state = .loading
                await selectVM.loadFromLocal(ctx: ctx, sessionId: sid,mode: .return)
                // FIX: dùng biến riêng cho return
                selectVM.state = selectVM.returnFlights.isEmpty ? .empty : .results
            }
            return
        }

        homeVM.selectedDepartFlight = outboundFlight
        selectVM.prepareForNewSearch(resetSession: false)
        selectVM.state = .loading

        let ok = await homeVM.searchReturnFlight(ctx: ctx)
        guard ok, let sid = homeVM.returnSessionId else {
            selectVM.state = .error("Failed to load return flights")
            return
        }
        await selectVM.loadFromLocal(ctx: ctx, sessionId: sid,mode: .return)
        selectVM.state = selectVM.returnFlights.isEmpty ? .empty : .results
        didLoadOnce = true
    }

    // MARK: - Subviews
    @ViewBuilder private func loadingView() -> some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 12) {

                Color.clear.frame(height: 8)

                VStack(spacing: 12) {

                    // Cheapest skeleton
                    FlightTicketSkeletonView()

                    // List skeleton
                    ForEach(0..<4, id: \.self) { _ in
                        FlightTicketSkeletonView()
                    }
                }
               // .frame(width: UI.colWidth)
                .frame(maxWidth: .infinity)
                Color.clear.frame(height: 20)
            }
            .background(Color(hex: "#EEF0F5"))
            .padding(.horizontal, UI.hInset)
            .padding(.bottom, 40)
        }
    }


    
    @ViewBuilder private func emptyStateView() -> some View {
        
        if hasActiveFilters {
            
            NoFlightsView(
                mode: .noFilteredResults,
                onNewSearch: {
                    withAnimation {
                        selectVM.activeSheet = .changeFlight
                    }
                },
                onRetry: {},
                onResetAll: {
                    selectVM.resetAll(for: selectVM.activeMode)
                    
                    Task {
                        await selectVM.applyLocalQuery(
                            ctx: ctx,
                            sessionId: homeVM.returnSessionId,
                            mode: .return
                        )
                    }
                }
            )
            .padding(.top, 16)
            
        } else {
            
            NoFlightsView(
                mode: .empty,
                onNewSearch: {
                    withAnimation {
                        selectVM.activeSheet = .changeFlight
                    }
                },
                onRetry: {
                    Task {
                        didLoadOnce = false
                        await loadReturnFlights()
                    }
                },
                onResetAll: {}
            )
            .padding(.top, 16)
        }
    }
    

    @ViewBuilder private func errorView(message: String) -> some View {
        NoFlightsView(
            mode: .error(message: message),
            onNewSearch: { bookingRouter.path.removeLast() },
            onRetry: { Task { didLoadOnce = false; await loadReturnFlights() } },
            onResetAll: {}
        )
        .padding(.top, 16)
    }

    
    @ViewBuilder
    private func resultsView() -> some View {
        ScrollView(showsIndicators: false) {

            VStack(spacing: 16) {

                VStack(spacing: 20) {

                    // MARK: - Depart Summary
                    RoundTripSummaryItem(
                        tagText: "Depart",
                        flight: outboundFlight,
                        onClose: {
                            // 🔥 FIX QUAN TRỌNG
                               selectVM.activeMode = .depart
                               selectVM.activeSheet = .none
                            
                            homeVM.selectedSegmentIndex = 0
                            // 🔥 ADD THIS
                            homeVM.shouldReloadDepartOnAppear = true
                            
                            bookingRouter.path.removeLast()
                        }
                    )
                    .frame(maxWidth: .infinity)

                    // MARK: - Cheapest Section
                    if let cheapest = selectVM.returnCheapest.first {

                        VStack(spacing: 12) {

                            HStack {
                                SectionTitle(title: "Cheapest")

                                Spacer()

                                FlightSortHeaderView {
                                    selectVM.activeSheet = .sort
                                }
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.top, 6)

                            FlightTicketItem3D(
                                item: cheapest,
                                onViewDetails: {
                                    selectVM.openDetails(for: cheapest)
                                },
                                onTap: {
                                    handleFlightTap(cheapest)
                                }
                            )
                            .frame(maxWidth: .infinity)
                        }
                       
                    }

                    // MARK: - All Flights
                    let cheapestId = selectVM.returnCheapest.first?.id
                    let otherFlights = selectVM.returnFlights.filter { $0.id != cheapestId }

                    if !otherFlights.isEmpty {

                        VStack(spacing: 12) {

                            SectionTitle(title: "All flights")
                             
                            LazyVStack(spacing: 12) {
                                ForEach(otherFlights) { item in
                                    FlightTicketItem3D(
                                        item: item,
                                        onViewDetails: {
                                            selectVM.openDetails(for: item)
                                        },
                                        onTap: {
                                            handleFlightTap(item)
                                        }
                                    )
                                    .frame(maxWidth: .infinity)
                                    .id(item.id)
                                }
                            }
                        }
                        
                    }
                }
               // .frame(width: UI.colWidth)
                .frame(maxWidth: .infinity)
              Color.clear.frame(height: 40)
            }

            .padding(.horizontal, UI.hInset)
            .padding(.bottom, 40)
        }
        .background(Color(hex: "#EEF0F5"))

    }
    
    // MARK: - Bottom Sheets + Global Overlays
    @ViewBuilder private func bottomSheetsOverlay() -> some View {
        Group {
            switch selectVM.activeSheet {
            case .sort:
                SortView(isPresented: Binding(
                    get: { selectVM.activeSheet == .sort },
                    set: { selectVM.activeSheet = $0 ? .sort : .none }
                ))
                .environmentObject(selectVM)
                .transition(.move(edge: .bottom).combined(with: .opacity))
                .zIndex(9999)

            case .traveler:
                TravelerView(isPresented: Binding(
                    get: { selectVM.activeSheet == .traveler },
                    set: { selectVM.activeSheet = $0 ? .traveler : .none }
                ))
                .environmentObject(selectVM)
                .transition(.move(edge: .bottom).combined(with: .opacity))
                .zIndex(9999)

            case .filter:
                FilterView(isPresented: Binding(
                    get: { selectVM.activeSheet == .filter },
                    set: { selectVM.activeSheet = $0 ? .filter : .none }
                ))
                .environmentObject(selectVM)
                .transition(.move(edge: .bottom).combined(with: .opacity))
                .zIndex(9999)

            case .changeFlight:
                ChangeFlightView()
                    .environmentObject(selectVM)
                    .transition(.move(edge: .top).combined(with: .opacity))
                    .zIndex(9999)

            case .details:
                FlightDetailsView(isPresented: Binding(
                    get: { selectVM.activeSheet == .details },
                    set: { selectVM.activeSheet = $0 ? .details : .none }
                ))
                .environmentObject(selectVM)
                .transition(.move(edge: .bottom).combined(with: .opacity))
                .zIndex(9999)
            
                // Add Thêm
            case .stops:
                StopsFilterView(isPresented: binding(.stops))
                    .environmentObject(selectVM)
                    .zIndex(9999)

            case .airlines:
                AirlinesFilterView(isPresented: binding(.airlines))
                    .environmentObject(selectVM)
                    .zIndex(9999)

            case .time:
                TimeFilterView(isPresented: binding(.time))
                    .environmentObject(selectVM)
                    .zIndex(9999)

            case .duration:
                DurationFilterView(isPresented: binding(.duration))
                    .environmentObject(selectVM)
                    .zIndex(9999)

            case .budget:
                BudgetFilterView(isPresented: binding(.budget))
                    .environmentObject(selectVM)
                    .zIndex(9999)

            case .none:
                EmptyView()
            }
        }
    }


    private func binding(_ sheet: ActiveBottomSheet) -> Binding<Bool> {
        Binding(
            get: { selectVM.activeSheet == sheet },
            set: { selectVM.activeSheet = $0 ? sheet : .none }
        )
    }
    // MARK: - Handle flight tap
    private func handleFlightTap(_ item: FlightItem) {
        selectVM.selectedDepartFlight = outboundFlight
        selectVM.selectedReturnFlight = item
        bookingRouter.path.append(.yourFlightDepart(outboundFlight))
    }
}


