

import SwiftUI

struct YourFlightViewReturnView: View {

    @EnvironmentObject var bookingRouter: BookingRouter
    @EnvironmentObject var homeVM: HomeViewModel
    @EnvironmentObject var selectVM: SelectFlightViewModel
    @EnvironmentObject var passengerVM: PassengerInfoViewModel

    @StateObject private var upVM = YourFlightViewModel()
    @State private var showUpPriceError: Bool = false
    @State private var isPreBookingLoading = false

    // State LA:
    @State private var showLanguageCurrencySheet = false
    @State private var selectedLanguage = "EN"
    @State private var selectedCurrency = "USD"
    @State private var selectedLanguageCode = "en"
    //

    let flight: FlightItem   // chuyến VỀ

    var body: some View {
        ZStack(alignment: .top) {
            Color(hex: "#F7F6FA").ignoresSafeArea()

            VStack(spacing: 0) {
                // ================= Banner =================
               
                AppHeaderView(
                    title: "Upgrade your return flight",
                    height: 290,
                    onBack: {
                        bookingRouter.path.removeLast()
                    },
                    onLangTap: {
                        showLanguageCurrencySheet = true
                    }
                )
             
                .clipped()
                .ignoresSafeArea(edges: .top)
                .frame(height: YFUI.bannerHeight)
                .zIndex(5)

                // ================= Scroll =================
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 16) {
                        Color.clear.frame(height: 8)

                      
                            VStack(alignment: .leading, spacing: 16) {
                                Text("Select your ticket type")
                                    .font(.system(size: 18, weight: .bold))
                                    .foregroundColor(Color(hex: "#0F1330"))
                                    .padding(.horizontal, YFUI.hInset)

                                contentBlock
                            }
                            .frame(maxWidth: .infinity)
                         

                        // ===== Bottom summary (TRONG scroll) =====
                        if let selectedTicket = upVM.selectedTicket {
                            HStack {
                               // Spacer()
                                BottomSummaryView(
                                    selectedModel: selectedTicket,
                                    paxCount: homeVM.adults + homeVM.children + homeVM.infants,
                                    onContinue: { onContinueReturn() },
                                    totalOverride: NSDecimalNumber(decimal: roundTripTotal()).doubleValue
                                )
                                .id(upVM.selectedTicket?.id)
                                .frame(maxWidth: .infinity)
                                .padding(.horizontal, YFUI.hInset)
                              //  Spacer()
                            }
                            .padding(.top, 8)
                        }

                        Spacer(minLength: 120)
                    }
                    .padding(.horizontal, 0)
                    .frame(maxWidth: .infinity)
                }
            }

            
            // ================= Floating Card =================
            .overlay(alignment: .top) {
                if let selectedTicket = upVM.selectedTicket {
                    HStack {
                    

                        TicketCardFromUpPrice(
                            card: selectedTicket,
                            context: .yourFlight,
                            leg: .return_,   // ⬅️ chiều về
                            onViewDetails: {
                                selectVM.openDetails(
                                    for: flight,
                                    overrideFlightId: selectedTicket.id
                                )
                            }
                        )
                        .frame(maxWidth: .infinity)
                        .frame(height: YFUI.cardHeight)
                        .padding(.horizontal, YFUI.hInset)
                        .shadow(color: .black.opacity(0.12),
                                radius: 12, x: 0, y: 6)

                     
                    }
                    .padding(.top, YFUI.bannerHeight - 180)
                    .zIndex(10)
                }
            }
            // 🔁 LOADING khi đang pre-booking
            if isPreBookingLoading {
                FullscreenLoadingView(
                    message: "Processing your booking.",
                    subtitle: "Please wait while we secure your flight"
                )
                .zIndex(20_000)
            }

        }
        .navigationBarBackButtonHidden(true)
        .toolbar(.hidden, for: .navigationBar)
        .overlay(detailsOverlay)
        .overlay(errorOverlay)
        .task(id: flight.flightId) {
       
            await upVM.fetchUpPrice(for: flight, itineraryType: .inbound) } // 👈 gọi INBOUND
        .onChange(of: upVM.selectedTicket?.id) { _, _ in
            if let t = upVM.selectedTicket { selectVM.selectedReturnTicket = t }
            if let c = upVM.selectedCard { selectVM.selectedReturnCard = c }
        }
        .onChange(of: selectVM.activeSheet) { _, newValue in
            if newValue == .details {
                selectVM.loadPriceDetailsIfNeeded()
                selectVM.loadFareRulesIfNeeded()
            }
        }
        .onChange(of: upVM.state) { _, newState in
            if case .error = newState {
                showUpPriceError = true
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

    // =====================================================
    // MARK: - Ticket list
    // =====================================================
    @ViewBuilder
    private var contentBlock: some View {
        switch upVM.state {
        case .idle, .loading:

          //  EmptyView()
            LazyVStack(spacing: 16) {
                    ForEach(0..<3, id: \.self) { _ in
                        HStack {
                            Spacer(minLength: 0)

                            FlightTicketSkeletonView()
                                .frame(maxWidth: .infinity)
                                .padding(.horizontal, YFUI.hInset)

                            Spacer(minLength: 0)
                        }
                    }
                }
                .padding(.top, 8)

        case .error(let msg):
            Text(msg).foregroundColor(.red).padding(.top, 16)

        case .loaded:
            LazyVStack(spacing: 12) {
                ForEach(upVM.ticketList, id: \.id) { ticket in
                    HStack {
                       
                        TicketTypeItemView(
                            model: ticket,
                            isSelected: ticket.id == upVM.selectedTicket?.id
                        )
                        .frame(maxWidth: .infinity)
                        .padding(.horizontal, YFUI.hInset)
                        .animation(.spring(response: 0.25, dampingFraction: 0.8), value: upVM.selectedTicket?.id)
                        .onTapGesture { upVM.selectTicket(ticket) }
                        
                    }
                }
            }
        }
    }
    
   
    @ViewBuilder
    private var errorOverlay: some View {
        Group {

            // 1️⃣ UpPrice error (khi load view)
            if showUpPriceError {
                FlightBookingFailedSheet(
                    isPresented: $showUpPriceError,
                    onBackToSelectFlight: {
                        homeVM.shouldReloadDepartOnAppear = true
                        homeVM.shouldReloadSelectFlightAfterError = true
                        passengerVM.resetForNewTrip()

                        withAnimation(.easeInOut) {
                            while let last = bookingRouter.path.last {
                                if case .selectFlight = last { break }
                                bookingRouter.path.removeLast()
                            }
                        }
                    },
                    titleOverride: upVM.failedBannerTitle,
                    subtitleOverride: upVM.failedBannerSubtitle,
                    errors: upVM.upPriceErrors
                )
            }

            // 2️⃣ ✅ BOOKING ERROR — NEW (CÁI MÀY THIẾU)
            if passengerVM.showBookingFailedPopup {
                FlightBookingFailedSheet(
                    isPresented: Binding(
                        get: { passengerVM.showBookingFailedPopup },
                        set: { passengerVM.showBookingFailedPopup = $0 }
                    ),
                    onBackToSelectFlight: {
                        homeVM.shouldReloadDepartOnAppear = true
                        homeVM.shouldReloadSelectFlightAfterError = true
                        passengerVM.resetForNewTrip()

                        withAnimation(.easeInOut) {
                            while let last = bookingRouter.path.last {
                                if case .selectFlight = last { break }
                                bookingRouter.path.removeLast()
                            }
                        }
                    },
                    titleOverride: passengerVM.failedBannerTitle,
                    subtitleOverride: passengerVM.failedBannerSubtitle,
                    errors: passengerVM.bookingFailedErrors
                )
            }
        }
    }
    
    // =====================================================
    // MARK: - ROUNDTRIP TOTAL (Decimal)
    // =====================================================

    func roundTripTotal() -> Decimal {
        // Depart: vé đi đã chọn
        let departPrice = Decimal(selectVM.selectedDepartTicket?.totalPrice ?? 0)

        // Return: vé về đã chọn
        let returnPrice = Decimal(selectVM.selectedReturnTicket?.totalPrice ?? 0)

        let total = departPrice + returnPrice

        return total
    }


    // =====================================================
    // MARK: - Continue action
    // =====================================================

//    private func onContinueReturn() {
//        guard let ticket = upVM.selectedTicket else { return }
//
//        Task { @MainActor in
//            selectVM.selectedReturnFlight = flight
//            selectVM.selectedReturnTicket = ticket
//            if let c = upVM.selectedCard {
//                selectVM.selectedReturnCard = c
//            }
//            
//            
//
//            // 🔥 PRE-BOOKING GIỐNG 100% YourFlightView
//            isPreBookingLoading = true
//            passengerVM.attach(selectVM: selectVM)
//
//            let ok = await passengerVM.createBooking(selectVM: selectVM)
//            if !ok || passengerVM.showBookingFailedPopup {
//                showUpPriceError = false
//                isPreBookingLoading = false
//                return
//            }
//
//            await passengerVM.fetchBookingSummaryAndApplyPrice()
//
//            isPreBookingLoading = false
//            bookingRouter.path.append(.passengerInfo)
//        }
//    }

    private func onContinueReturn() {
        guard let ticket = upVM.selectedTicket else { return }

        Task { @MainActor in

            // =====================================================
            // 1. SET RETURN FLIGHT DATA
            // =====================================================

            selectVM.selectedReturnFlight = flight
            selectVM.selectedReturnTicket = ticket

            // =====================================================
            // 2. FIX 🔥 CREATE NEW RETURN CARD (IMMUTABLE MODEL)
            // =====================================================

            if let c = upVM.selectedCard {

                let updatedCard = UpPriceCardModel(
                    id: c.id,
                    airlineLogo: c.airlineLogo,
                    airlineName: c.airlineName,
                    cabinName: c.cabinName,

                    // 🔥 override return date từ ticket
                    departDateText: ticket.departDateText!,
                    departTimeText: c.departTimeText,
                    departCity: c.departCity,
                    departCode: c.departCode,

                    arriveDateText: ticket.arriveDateText!,
                    arriveTimeText: c.arriveTimeText,
                    arriveCity: c.arriveCity,
                    arriveCode: c.arriveCode,

                    stops: c.stops,
                    stopDurationText: c.stopDurationText,
                    avgPriceText: c.avgPriceText,
                    totalPrice: c.totalPrice,
                    currency: c.currency
                )

                selectVM.selectedReturnCard = updatedCard
            }

            // =====================================================
            // 3. FIX 🔥 SET RETURN FLIGHT DATE (PASSENGER VALIDATION)
            // =====================================================

            if let rawDate = ticket.departDateText,
               let flightDate = DateParser.parseFlightDate(rawDate) {

                selectVM.departureDate = flightDate
                passengerVM.departureDate = flightDate

            } else {
                assertionFailure("❌ Cannot parse return departDateText = \(ticket.departDateText ?? "nil")")
            }

            // =====================================================
            // 4. PRE-BOOKING FLOW
            // =====================================================

            isPreBookingLoading = true

            passengerVM.attach(homeVM: homeVM)

            let ok = await passengerVM.createBooking(selectVM: selectVM)

            if !ok || passengerVM.showBookingFailedPopup {

                showUpPriceError = false
                isPreBookingLoading = false
                return
            }

            // =====================================================
            // 5. FETCH BOOKING SUMMARY
            // =====================================================

            await passengerVM.fetchBookingSummaryAndApplyPrice()

            isPreBookingLoading = false

            // =====================================================
            // 6. NAVIGATE
            // =====================================================

            bookingRouter.path.append(.passengerInfo)
        }
    }

    // =====================================================
    // MARK: - Details overlay
    // =====================================================
    @ViewBuilder
    private var detailsOverlay: some View {
        if selectVM.activeSheet == .details {
            FlightDetailsView(
                isPresented: Binding(
                    get: { selectVM.activeSheet == .details },
                    set: { selectVM.activeSheet = $0 ? .details : .none }
                ),
                showPriceTab: false
            )
            .environmentObject(selectVM)
            .transition(.move(edge: .bottom).combined(with: .opacity))
            .zIndex(9999)
        }
    }
}
