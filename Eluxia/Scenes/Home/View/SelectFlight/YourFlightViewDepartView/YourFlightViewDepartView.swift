

import SwiftUI

enum YFUI {
    static let hInset: CGFloat = 20

    static let bannerHeight: CGFloat = 290
    static let floatingCardTopOffset: CGFloat = 180   // giống SelectFlightView: bannerHeight - 180
    static let cardHeight: CGFloat = 176
    static let horizontalPadding: CGFloat = 8
    static let colWidth: CGFloat = 380
}

struct YourFlightViewDepartView: View {

    @EnvironmentObject var bookingRouter: BookingRouter
    @EnvironmentObject var homeVM: HomeViewModel
    @EnvironmentObject var selectVM: SelectFlightViewModel
    @EnvironmentObject var passengerVM: PassengerInfoViewModel

    @StateObject private var upVM = YourFlightViewModel()
    @State private var showUpPriceError: Bool = false

    // State LA:
    @State private var showLanguageCurrencySheet = false
    @State private var selectedLanguage = "EN"
    @State private var selectedCurrency = "USD"
    @State private var selectedLanguageCode = "en"
    //
    
    let flight: FlightItem   // chuyến ĐI

    var body: some View {
        ZStack(alignment: .top) {
            Color(hex: "#F7F6FA").ignoresSafeArea()

            VStack(spacing: 0) {
                // ================= Banner =================
                AppHeaderView(
                    title: "Upgrade your flight",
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
                                        onContinue: { onContinueDepart() },   // ⬅️ hành vi nút
                                        totalOverride: NSDecimalNumber(decimal: roundTripTotal()).doubleValue
                                                        )
                                .frame(maxWidth: .infinity)
                                .padding(.horizontal, YFUI.hInset)
                               // Spacer()
                            }
                            .padding(.top, 8)
                        }

                        Spacer(minLength: 120)
                    }
                   // .padding(.horizontal, YFUI.hInset)
                    .padding(.horizontal, 0)
                    .frame(maxWidth: .infinity)
                }
            }

            // ================= Floating Card =================
            .overlay(alignment: .top) {
                if let selectedTicket = upVM.selectedTicket {
                    HStack {
                       // Spacer()

                        TicketCardFromUpPrice(
                            card: selectedTicket,
                            context: .yourFlight,
                            leg: .depart,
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

                       // Spacer()
                    }
                    .padding(.top, YFUI.bannerHeight - 180)
                    .zIndex(10)
                }
            }
        }
        .navigationBarBackButtonHidden(true)
        .toolbar(.hidden, for: .navigationBar)
        .overlay(detailsOverlay)
        .overlay(errorOverlay)
        .task(id: flight.flightId) {
 
            await upVM.fetchUpPrice(for: flight, itineraryType: .outbound) }
        .onChange(of: upVM.selectedTicket?.id) { _, _ in
            if let t = upVM.selectedTicket { selectVM.selectedDepartTicket = t }
            if let c = upVM.selectedCard { selectVM.selectedDepartCard = c }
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

           // EmptyView()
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
                  //  HStack {
                      //  Spacer(minLength: 0)
                        TicketTypeItemView(
                            model: ticket,
                            isSelected: ticket.id == upVM.selectedTicket?.id
                        )
                        .frame(maxWidth: .infinity)
                        .padding(.horizontal, YFUI.hInset)
                        .animation(.spring(response: 0.25, dampingFraction: 0.8), value: upVM.selectedTicket?.id)
                        .onTapGesture { upVM.selectTicket(ticket) }
                      //  Spacer(minLength: 0)
                   // }
                }
            }
        }
    }

    @ViewBuilder
    private var errorOverlay: some View {
        if showUpPriceError {
            FlightBookingFailedSheet(
                isPresented: $showUpPriceError,
                onBackToSelectFlight: {
                    homeVM.shouldReloadDepartOnAppear = true
                    homeVM.shouldReloadSelectFlightAfterError = true
                    // clear trip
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
    }

    // =====================================================
    // MARK: - ROUNDTRIP TOTAL (Decimal)
    // =====================================================
    /// Tính tổng giá cho round-trip, luôn có giá nếu đã chọn vé đi hoặc vé về
    /// Tính tổng giá round-trip chính xác
    func roundTripTotal() -> Decimal {
        // Depart: vé đi đã chọn hoặc fallback lên vé đang chọn (upVM)
        let departPrice = Decimal(selectVM.selectedDepartTicket?.totalPrice ?? upVM.selectedTicket?.totalPrice ?? 0)

        // Return: chỉ tính nếu đã chọn returnTicket, nếu chưa chọn → 0
        let returnPrice = Decimal(selectVM.selectedReturnFlight?.totalPrice ?? 0)

        let total = departPrice + returnPrice

        return total
    }
    
    // =====================================================
    // MARK: - Continue action
    // =====================================================
    private func onContinueDepart() {
        guard let ticket = upVM.selectedTicket else { return }

        selectVM.selectedDepartFlight = flight
        selectVM.selectedDepartTicket = ticket

        if let c = upVM.selectedCard { selectVM.selectedDepartCard = c }

        // Sang màn chọn ticket return
        if let returnFlight = selectVM.selectedReturnFlight {
            bookingRouter.path.append(.yourFlightReturn(returnFlight))
        } else {
            bookingRouter.path.removeLast()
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
