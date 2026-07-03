//

import SwiftUI

// ✅ Thay UIConst cho đồng nhất
private enum UI {
    static let hInset: CGFloat = 8
    static let colWidth: CGFloat = 380
    static let headerHeight: CGFloat = 148
    static let infoCardHeight: CGFloat = 56
}

struct SelectFlightView: View {
    @EnvironmentObject var bookingRouter: BookingRouter
    @EnvironmentObject var homeVM: HomeViewModel
    @Environment(\.modelContext) private var ctx
    @EnvironmentObject var passengerVM: PassengerInfoViewModel
    @State private var hasInitialLoad = false
    @StateObject var vm = SelectFlightViewModel()
    
    // State LA:
    @State private var showLanguageCurrencySheet = false
    @State private var selectedLanguage = "EN"
    @State private var selectedCurrency = "USD"
    @State private var selectedLanguageCode = "en"
    
    @State private var didAppearOnce = false

    private var bannerTitle: String {
        switch homeVM.tripType {
        case .oneWay:   return "Select flight"
        case .roundTrip:
            return homeVM.selectedSegmentIndex == 0 ? "Departure flight" : "Departure flight"
        }
    }
    private var hasActiveFilters: Bool { vm.selectedFilterCount(for: vm.activeMode) > 0 }
    @MainActor
     private func resetForNewSearch(fullResetSession: Bool = true) {
         // 1. Clear toàn bộ VM màn chọn vé
         vm.prepareForNewSearch(resetSession: fullResetSession)   // ✅ dùng hàm mày đã có
         // 2. Clear hết booking/passenger/contact/add-ons, KHÔNG giữ contact
         passengerVM.resetForNewTrip()
     }

    var body: some View {
        ZStack(alignment: .top) {
            Color(hex: "#F7F6FA").ignoresSafeArea()

            VStack(spacing:0) {

                AppHeaderView(
                    title: bannerTitle,
                    height: 148,
                    onBack: {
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
                    isReturn: false,
                    onTap: {
                        vm.openedFromReturnScreen = false
                        vm.activeSheet = .changeFlight
                    },
                    onEdit: {
                        vm.openedFromReturnScreen = false
                        vm.activeSheet = .changeFlight
                    }
                )
      
                .environmentObject(homeVM)
                .frame(height: UI.infoCardHeight)
                .clipped()
                
                FlightFilterBar(
                    isLoading: vm.state == .loading
                )
                    .environmentObject(homeVM)
                    .frame(height: 60)
                    .clipped()
               
                // Main content based on vm.state
                Group {
                    switch vm.state {
                    case .loading:
                        loadingView()
                
                    case .empty:
                        emptyStateView()

                    case .error(let message):
                        errorView(message: message)

                    case .results:
                        resultsView()
                    }
                }
            }
            .ignoresSafeArea(edges: .top)
        }
        .navigationBarBackButtonHidden(true)
        .toolbar(.hidden, for: .navigationBar)
        .overlay(bottomSheetsOverlay())
        .overlay(globalOverlays())
        .onAppear {
            
            vm.tripType = homeVM.tripType
            DispatchQueue.main.async {
                    homeVM.selectedSegmentIndex = 0   // force sync sau navigation
                }
            vm.activeMode = .depart
            vm.returnFlights = []            // 🔥 FIX 2
            vm.returnCheapest = []
        }

        // Reset summary when entering
        .onAppear {
            homeVM.selectedSegmentIndex = 0
            if homeVM.tripType == .oneWay {
                vm.selectedSummaryFlight = nil
                vm.selectedReturnFlight = nil
               
            }
            homeVM.isSelectFlightVisible = true
            homeVM.showSessionExpiredPopup = false
            Task { @MainActor in
                homeVM.scheduleExpiryWatcherForSelectScreen()
            }
            
        }
        .onDisappear {
            homeVM.isSelectFlightVisible = false
            homeVM.showSessionExpiredPopup = false
        }

        // Lifecycle: API call if session is not set, then read from local
        
        .task {

            await MainActor.run {
                vm.state = .loading
                vm.activeMode = .depart
                vm.activeSheet = .none
               
            }
            // 🔥 NEW FIX BLOCK
            if homeVM.shouldReloadDepartOnAppear {
                
               
                print(" KEY SEARCH START==========")
                print(homeVM.tripType)

                print(homeVM.flights.first?.fromCode ?? "nil")
                print(homeVM.flights.first?.toCode ?? "nil")

                print(homeVM.departDate)
                print(" END==========")

                
                homeVM.shouldReloadDepartOnAppear = false

                vm.state = .loading
                // 🔥 CALL API DEPART AGAIN (IMPORTANT)
                await homeVM.searchFlights(ctx: ctx)

                await vm.loadFromLocal(
                    ctx: ctx,
                    sessionId: homeVM.currentSessionId,
                    mode: .depart,
                    shouldResetFilters: true
                )

                vm.state = vm.departFlights.isEmpty ? .empty : .results
                await MainActor.run {
                    vm.state = vm.departFlights.isEmpty ? .empty : .results
                }
                return
            }
           
            // normal flow
            await vm.loadFromLocal(
                ctx: ctx,
                sessionId: homeVM.currentSessionId,
                mode: .depart,
                shouldResetFilters: true
            )

            await MainActor.run {
             
                vm.state = vm.departFlights.isEmpty ? .empty : .results
            }
            
        }
        
        .onChange(of: homeVM.shouldReloadSelectFlightAfterError) { _, needReload in
            guard needReload else { return }

            Task {
                await MainActor.run {
                    // reset flag để không loop
                    homeVM.shouldReloadSelectFlightAfterError = false
                    homeVM.selectedSegmentIndex = 0
                    // ✅ ADDED: clear local trước khi reload sau error
                    // note true
                        vm.prepareForNewSearch(resetSession: false)
                        passengerVM.resetForNewTrip()
                               // ✅ END ADDED
                    
                    vm.state = .loading
                }
                
                // IMPORTANT
              //  try? await Task.sleep(nanoseconds: 150_000_000)
                // Gọi lại API như bạn đã làm ở onRefresh trong SessionExpiredSheet
                let ok = await homeVM.refreshSearch(ctx: ctx)

                await vm.loadFromLocal(
                    ctx: ctx,
                    sessionId: homeVM.currentSessionId, mode: .depart,
                    shouldResetFilters: true  // tuỳ bạn, có thể giữ filter hoặc reset
                )

                await MainActor.run {
                    homeVM.lastSearchHasResults = !vm.departFlights.isEmpty

                    if ok {
                        homeVM.scheduleExpiryWatcherForSelectScreen()
                        vm.state = vm.departFlights.isEmpty ? .empty : .results
                    } else {
                        vm.state = .error("Unable to refresh search. Please try again.")
                    }
                }
            }
        }
        .sheet(isPresented: $showLanguageCurrencySheet) {
            LanguageCurrencyBottomSheetView(
                isPresented: $showLanguageCurrencySheet,
                selectedLanguage: $selectedLanguage,
                selectedCurrency: $selectedCurrency,
                selectedLanguageCode: $selectedLanguageCode
            )
        }
    }
    
    // MARK: - Subviews (@ViewBuilder)
    
    @ViewBuilder private func loadingView() -> some View {
        ScrollView(showsIndicators: false) {
            
            VStack(spacing: 12) {
                // 🔥 optional: top shimmer space (giống real UI gap)
                Color.clear.frame(height: 8)
                VStack(spacing: 12) {
                    // 🔥 skeleton "cheapest card"
                    FlightTicketSkeletonView()
                    // 🔥 skeleton list
                    ForEach(0..<4, id: \.self) { _ in
                        FlightTicketSkeletonView()
                    }
                }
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
                
                    withAnimation(.easeInOut) { vm.activeSheet = .changeFlight }
                },
                onRetry: {},
                onResetAll: {
                    vm.resetAll(for: vm.activeMode)
           
                    Task {
                        await vm.applyLocalQuery(ctx: ctx, sessionId: homeVM.currentSessionId, mode: .depart)
                    }
                }
            )
            .padding(.top, 16)
        } else {
            NoFlightsView(
                mode: .empty,
                onNewSearch: {
                    withAnimation(.easeInOut) { vm.activeSheet = .changeFlight }
                },
                onRetry: {

                    Task {
                        
                        await MainActor.run {
                                   // ✅ ADDED: clear local trước khi Retry API ở màn lỗi
                                   homeVM.selectedSegmentIndex = 0
                                   vm.prepareForNewSearch(resetSession: true)
                                   passengerVM.resetForNewTrip()
                                   // ✅ END ADDED
                               }
                        
                        vm.state = .loading
                        let ok = await homeVM.refreshSearch(ctx: ctx)
                        await vm.loadFromLocal(ctx: ctx,
                                               sessionId: homeVM.currentSessionId, mode: .depart,
                                               shouldResetFilters: true)   // ← giữ nếu bạn muốn reset filter
                        if ok {
                            await MainActor.run {
                                homeVM.lastSearchHasResults = !vm.departFlights.isEmpty
                                homeVM.scheduleExpiryWatcherForSelectScreen()
                            }
                        } else {
                            await MainActor.run {
                                homeVM.showSessionExpiredPopup = true
                            }
                        }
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
            onNewSearch: {
                bookingRouter.path.removeLast()
            },
            onRetry: {

                Task {
                    
                    await MainActor.run {
                                // ✅ ADDED: clear local trước khi Retry API
                                vm.prepareForNewSearch(resetSession: true)
                                passengerVM.resetForNewTrip()
                                // ✅ END ADDED
                            }
                    
                    vm.state = .loading
                    let ok = await homeVM.refreshSearch(ctx: ctx)
                    await vm.loadFromLocal(ctx: ctx,
                                           sessionId: homeVM.currentSessionId, mode: .depart,
                                           shouldResetFilters: true)   // ← giữ nếu bạn muốn reset filter
                    if ok {
                        await MainActor.run {
                            homeVM.lastSearchHasResults = !vm.departFlights.isEmpty
                            homeVM.scheduleExpiryWatcherForSelectScreen()
                        }
                    } else {
                        await MainActor.run {
                            homeVM.showSessionExpiredPopup = true
                        }
                    }
                }
                
            },
            onResetAll: {}
        )
        .padding(.top, 16)
    }

    @ViewBuilder private func resultsView() -> some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 16) {
                // ==== COLUMN CHUNG: width = UI.colWidth ====
                VStack(spacing: 20) {
                    // MARK: - Cheapest
                    if let cheapest = vm.departCheapest.first {
                        VStack(spacing: 12) {
                            // 🔥 SORT + CHEAPEST HEADER (NEW)
                              HStack {
                                  SectionTitle(title: "Cheapest")
                                  Spacer()
                                  FlightSortHeaderView {
                                      vm.activeSheet = .sort
                                  }
                              }
                              .frame(maxWidth: .infinity)   // 👈 key: kéo sát theo card content
                              .padding(.top, 6)
                            FlightTicketItem3D(
                                item: cheapest,
                                onViewDetails: { vm.openDetails(for: cheapest) },
                                onTap: { handleFlightTap(cheapest) }
                            )
                            .frame(maxWidth: .infinity)
                        }
                    }

                    // MARK: - All flights (LOẠI BỎ cheapest khỏi list)
                    let cheapestId = vm.departCheapest.first?.id
                    let otherFlights: [FlightItem] = {
                        guard let cid = cheapestId else { return vm.departFlights }
                        return vm.departFlights.filter { $0.id != cid }
                    }()

                    if !otherFlights.isEmpty {
                        VStack(spacing: 12) {
                            SectionTitle(title: "All flights")
                            LazyVStack(spacing: 12) {
                                ForEach(otherFlights, id: \.id) { item in
                                    FlightTicketItem3D(
                                        item: item,
                                        onViewDetails: { vm.openDetails(for: item) },
                                        onTap: { handleFlightTap(item) }
                                    )
                                    .frame(maxWidth: .infinity)
                                    .id(item.id)
                                }
                            }
                        }
                    }
                }
                // 👇 CỘT CHUNG: rộng 340, căn giữa, cùng logic với card nổi
                  .frame(maxWidth: .infinity)
                  .padding(.horizontal, 8)

                Color.clear.frame(height: 40)
            }
            .padding(.horizontal, UI.hInset)
            .padding(.bottom, 40)
        }
        .background(Color(hex: "#EEF0F5")) // 🔥 ADD HERE
    }

    // MARK: - Overlays

    @ViewBuilder private func bottomSheetsOverlay() -> some View {
        Group {
            switch vm.activeSheet {
            case .sort:
                SortView(isPresented: Binding(
                    get: { vm.activeSheet == .sort },
                    set: { vm.activeSheet = $0 ? .sort : .none }
                ))
                .environmentObject(vm)
                .transition(.move(edge: .bottom).combined(with: .opacity))
                .zIndex(9999)

            case .traveler:
                TravelerView(isPresented: Binding(
                    get: { vm.activeSheet == .traveler },
                    set: { vm.activeSheet = $0 ? .traveler : .none }
                ))
                .environmentObject(vm)
                .transition(.move(edge: .bottom).combined(with: .opacity))
                .zIndex(9999)

            case .filter:
                FilterView(isPresented: Binding(
                    get: { vm.activeSheet == .filter },
                    set: { vm.activeSheet = $0 ? .filter : .none }
                ))
                .environmentObject(vm)
                .transition(.move(edge: .bottom).combined(with: .opacity))
                .zIndex(9999)

            case .changeFlight:
                ChangeFlightView()
                    .environmentObject(vm)
                    .transition(.move(edge: .top).combined(with: .opacity))
                    .zIndex(9999)

            case .details:
                FlightDetailsView(isPresented: Binding(
                    get: { vm.activeSheet == .details },
                    set: { vm.activeSheet = $0 ? .details : .none }
                ))
                .environmentObject(vm)
                .transition(.move(edge: .bottom).combined(with: .opacity))
                .zIndex(9999)
                
           // ADD thêm mới :
            case .stops:
                StopsFilterView(isPresented: binding(.stops))
                    .environmentObject(vm)
                    .zIndex(9999)

            case .airlines:
                AirlinesFilterView(isPresented: binding(.airlines))
                    .environmentObject(vm)
                    .zIndex(9999)

            case .time:
                TimeFilterView(isPresented: binding(.time))
                    .environmentObject(vm)
                    .zIndex(9999)

            case .duration:
                DurationFilterView(isPresented: binding(.duration))
                    .environmentObject(vm)
                    .zIndex(9999)

            case .budget:
                BudgetFilterView(isPresented: binding(.budget))
                    .environmentObject(vm)
                    .zIndex(9999)

            case .none:
                EmptyView()
            }
        }
    }
    
    @ViewBuilder private func globalOverlays() -> some View {
        Group {
            SessionExpiredSheet(
                isPresented: $homeVM.showSessionExpiredPopup,
                onNavigateBackToSelectFlight: { },
                onRefresh: {
                    await MainActor.run {
                        // ĐÓNG POPUP LUÔN, ĐỪNG BẬT LẠI Ở DƯỚI
                       // homeVM.showSessionExpiredPopup = false
                        homeVM.selectedSegmentIndex = 0
                        // ✅ ADDED: clear local trước khi refresh vì session hết hạn
                        // NOTE true
                        vm.prepareForNewSearch(resetSession: false)
                        passengerVM.resetForNewTrip()
                        // ✅ END ADDED
                        vm.state = .loading
                        
                    }
                    
                    // 2. CHO SWIFTUI RENDER FRAME LOADING
        
                    let ok = await homeVM.refreshSearch(ctx: ctx)
                    // Luôn cố load local, dù ok hay không
                    await vm.loadFromLocal(ctx: ctx, sessionId: homeVM.currentSessionId, mode: .depart)

                    await MainActor.run {
                        homeVM.lastSearchHasResults = !vm.departFlights.isEmpty

                        if ok {
                            // Chỉ schedule watcher khi API thực sự OK
                            homeVM.scheduleExpiryWatcherForSelectScreen()
                            // Nếu không có flight → vm.state = .empty
                            vm.state = vm.departFlights.isEmpty ? .empty : .results
                        } else {
                            // API fail / session hết hạn → cho về error, KHÔNG BẬT POPUP LẠI
                            vm.state = .error("Unable to refresh search. Please try again.")
                        }
                    }

                    return ok
                }
            )

        }
    }

    // MARK: - Handle selecting flight
    private func handleFlightTap(_ item: FlightItem) {
        switch homeVM.tripType {
        case .oneWay:
            bookingRouter.path.append(.yourFlight(item))
        case .roundTrip:
            vm.selectedDepartFlight = item
            withAnimation {
                       bookingRouter.path.append(.returnFlight(outbound: item))
                       homeVM.selectedSegmentIndex = 1
                   }
        }
    }
    
    private func binding(_ sheet: ActiveBottomSheet) -> Binding<Bool> {
        Binding(
            get: { vm.activeSheet == sheet },
            set: { vm.activeSheet = $0 ? sheet : .none }
        )
    }
    

}

struct SectionTitle: View {
    let title: String

    var body: some View {
        HStack {
            Text(title)
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(Color(hex: "#0F1330"))
              
            Spacer()
        }
        .padding(.top, 8)
    }
}
