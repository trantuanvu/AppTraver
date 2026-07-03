
import SwiftUI

struct YourFlightView: View {
    @EnvironmentObject var bookingRouter: BookingRouter
    @EnvironmentObject var homeVM: HomeViewModel
    @EnvironmentObject var selectVM: SelectFlightViewModel
    @StateObject private var upVM = YourFlightViewModel()
    @EnvironmentObject var passengerVM: PassengerInfoViewModel
    @State private var isPreBookingLoading = false
    
    // State LA:
    @State private var showLanguageCurrencySheet = false
    @State private var selectedLanguage = "EN"
    @State private var selectedCurrency = "USD"
    @State private var selectedLanguageCode = "en"
    
    
    // MARK: - UI constants (giống style PassengerInformationView / SelectFlightView)
    private enum UI {
        static let hInset: CGFloat = 20

        static let bannerHeight: CGFloat = 290
        static let floatingCardTopOffset: CGFloat = 180   // giống SelectFlightView: bannerHeight - 180
        static let cardHeight: CGFloat = 176
        static let horizontalPadding: CGFloat = 8
        static let colWidth: CGFloat = 380
    }
    
    let flight: FlightItem
    @State private var isSelected: Bool = true
    @State private var selectedIndex: Int? = nil
    private var key: String { "\(flight.flightId)|\(flight.searchId)|\(flight.itineraryType)" }
    @State private var showUpPriceError: Bool = false
    
    // MARK: - Safe area (nếu sau này cần dùng)
    private func safeTopInset() -> CGFloat {
        UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .first?.windows.first?.safeAreaInsets.top ?? 0
    }
    
    var body: some View {
        ZStack(alignment: .top) {
            Color(hex: "#F7F6FA").ignoresSafeArea()
            
            // ===== Banner + Scroll content =====
            VStack(spacing: 0) {
              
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
                .frame(height: UI.bannerHeight)
                .zIndex(5)
                
                // Nội dung scroll bên dưới
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 16) {
                        // Chừa khoảng trống phía trên để card nổi không đè text đầu
                        Color.clear.frame(height: 8)
                       
                        VStack(spacing: 16) {
                                Text("Select your ticket type")
                                    .font(.system(size: 18, weight: .bold))
                                    .foregroundColor(Color(hex: "#0F1330"))
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .padding(.horizontal, UI.hInset)
                                
                                contentBlock()
                            }
                      
                        .frame(maxWidth: .infinity)
                    
                        // BottomSummaryView NẰM TRONG SCROLLVIEW
                        if let selectedTicket = upVM.selectedTicket {
                            HStack {
                       
                                BottomSummaryView(
                                    selectedModel: selectedTicket,
                                    paxCount: homeVM.adults + homeVM.children + homeVM.infants,
                                    onContinue: { handleContinue(ticket: selectedTicket) },
                                    totalOverride: nil
                                )

                                .frame(maxWidth: .infinity)
                                .padding(.horizontal, UI.hInset)
                            }
                            .padding(.top, 8)
                        }
                        
                        Spacer(minLength: 120)
                    }
                    .padding(.horizontal, 0)
                    .frame(maxWidth: .infinity)
                }
            }
            // ===== CARD NỔI: nằm NGOÀI ScrollView, overlay giống code cũ / SelectFlightView =====
            .overlay(alignment: .top) {
                if let selectedTicket = upVM.selectedTicket {
                    HStack {
                     
                        TicketCardFromUpPrice(
                            card: selectedTicket,
                            context: .yourFlight,
                            onViewDetails: {
                                selectVM.openDetails(for: flight,
                                                     overrideFlightId: selectedTicket.id)
                            }
                        )

                        .frame(maxWidth: .infinity)
                        .frame(height: UI.cardHeight)
                        .padding(.horizontal, UI.hInset)
                        .shadow(color: .black.opacity(0.12), radius: 12, x: 0, y: 6)
                        .environmentObject(selectVM)
                        .environmentObject(homeVM)
                      
                    }
                   // .padding(.top, UI.bannerHeight - UI.floatingCardTopOffset) // giống SelectFlightView: bannerHeight - 180
                    .padding(.top, UI.bannerHeight - 180)
                    .allowsHitTesting(true)
                    .zIndex(10)
                }
            }
            
            // 🔁 LOADING khi đang pre-booking
                    if isPreBookingLoading {
                        FullscreenLoadingView(message: "Processing your booking.", subtitle: "Please wait while we secure your flight")
                            .transition(.opacity)
                            .zIndex(20_000)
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
        
        .navigationBarBackButtonHidden(true)
        .toolbar(.hidden, for: .navigationBar)
        .overlay(detailsOverlay)
        // API gọi theo flight
        .task(id: flight.flightId) {
            await MainActor.run {
                isPreBookingLoading = true        // ✅ FIX: BẬT FULLSCREEN LOADING
            }
            await upVM.fetchUpPrice(for: flight, itineraryType: .outbound) // 👉 API UpPrice

            await MainActor.run {
                isPreBookingLoading = false       // ✅ FIX: TẮT LOADING
            }
        }

        .onChange(of: selectVM.activeSheet) { _, newValue in
            if newValue == .details {
                selectVM.loadPriceDetailsIfNeeded()
                selectVM.loadFareRulesIfNeeded()
            }
            
        }
        // Khi upVM chọn ticket → sync sang selectVM
        .onChange(of: upVM.selectedTicket?.id) { _, _ in
            if let t = upVM.selectedTicket {
                selectVM.selectedDepartTicket = t
            }
            if let c = upVM.selectedCard {
                selectVM.selectedDepartCard = c
            }
        }
        .onChange(of: upVM.state) { _, newState in
            if case .error = newState {
                showUpPriceError = true
            }
        }
        .overlay(errorOverlay)
    }
    
    // MARK: - Content Block cho list ticket
    @ViewBuilder
    private func contentBlock() -> some View {
        switch upVM.state {
        case .idle, .loading:

           // EmptyView()
            LazyVStack(spacing: 16) {
                  ForEach(0..<3, id: \.self) { _ in
                      HStack {
                          Spacer(minLength: 0)
                          
                          FlightTicketSkeletonView()
                             
                              .frame(maxWidth: .infinity)
                              .padding(.horizontal, UI.hInset)
                          
                          Spacer(minLength: 0)
                      }
                  }
              }
              .padding(.top, 8)
            
        case .error(let msg):
            Text(msg)
                .foregroundColor(.red)
                .padding(.top, 16)
        case .loaded:
            LazyVStack(spacing: 12) {
                ForEach(upVM.ticketList, id: \.id) { ticket in
                  //  HStack {
                     //   Spacer(minLength: 0)
                        TicketTypeItemView(
                            model: ticket,
                            isSelected: ticket.id == upVM.selectedTicket?.id
                        )
                       
                        .frame(maxWidth: .infinity)
                        .padding(.horizontal, UI.hInset)
                        .animation(.spring(response: 0.25, dampingFraction: 0.8), value: upVM.selectedTicket?.id)
                        .onTapGesture {
                            upVM.selectTicket(ticket)
                            if let selectedTicket = upVM.selectedTicket {
                                selectVM.selectedDepartTicket = selectedTicket
                            }
                        }
                }
            }
        }
    }
  
    @ViewBuilder
    private var errorOverlay: some View {
        Group {
            // 1) Lỗi UpPrice (code bạn đang có)
            if showUpPriceError {
                FlightBookingFailedSheet(
                    isPresented: $showUpPriceError,
                    onBackToSelectFlight: {
                        homeVM.shouldReloadDepartOnAppear = true
                        homeVM.shouldReloadSelectFlightAfterError = true
                        // 🔥 Clear toàn bộ trip cũ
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

            // 2) Lỗi Booking (từ passengerVM) – NEW
            if passengerVM.showBookingFailedPopup {
                FlightBookingFailedSheet(
                    isPresented: Binding(
                        get: { passengerVM.showBookingFailedPopup },
                        set: { passengerVM.showBookingFailedPopup = $0 }
                    ),
                    onBackToSelectFlight: {
                        homeVM.shouldReloadDepartOnAppear = true
                        homeVM.shouldReloadSelectFlightAfterError = true
                        // 🔥 Clear toàn bộ trip cũ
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

    @ViewBuilder
    private var detailsOverlay: some View {
        Group {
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
                .zIndex(9999)  // cho đồng bộ với PassengerInformationView
                .allowsHitTesting(true)
            } else {
                EmptyView()
            }
        }
    }

    // MARK: - Continue (refactor: pre-booking trước khi sang Passenger)
    private func handleContinue(ticket: TicketTypeModel) {
        let chosenCard = upVM.selectedCard

        Task { @MainActor in
            // 1. Set selection vào selectVM như cũ
            switch homeVM.tripType {
            case .oneWay:
                selectVM.selectedDepartFlight = flight
                selectVM.selectedDepartTicket = upVM.selectedTicket ?? ticket
                if let c = chosenCard {
                    selectVM.selectedDepartCard = c
                }

            case .roundTrip:
                if selectVM.selectedDepartFlight == nil {
                    // Đang chọn chiều đi
                    selectVM.selectedDepartFlight = flight
                    selectVM.selectedDepartTicket = ticket
                    if let c = chosenCard {
                        selectVM.selectedDepartCard = c
                    }
                    selectVM.isDepartFlight = false
                    bookingRouter.path.removeLast()
                    return
                } else {
                    // Đang chọn chiều về
                    selectVM.selectedReturnFlight = flight
                    selectVM.selectedReturnTicket = ticket
                    if let c = chosenCard {
                        selectVM.selectedReturnCard = c
                    }
                }
            }
            
            // =====================================================
                  // FIX 2️⃣ – 🔥 GỐC BUG QC: SET NGÀY BAY THẬT
                  // =====================================================
            
                  if let rawDate = ticket.departDateText,
                     let flightDate = DateParser.parseFlightDate(rawDate) {
                    //  print("✅ NGÀY CHUYẾN BAY ĐI =", flightDate)
                      // 👉 SET VÀO SELECT VM (NGUỒN CHUẨN)
                      selectVM.departureDate = flightDate
                      // 👉 SET SANG PASSENGER VM (DOB / PASSPORT DÙNG)
                      passengerVM.departureDate = flightDate
                   //   print("✅ FIX departureDate =", passengerVM.departureDate)

                  } else {
                      assertionFailure("❌ Không parse được departDateText = \(ticket.departDateText ?? "nil")")
                  }

            // Chỉ pre-booking khi đã đủ flight (oneWay, hoặc roundTrip đã chọn xong return)
            isPreBookingLoading = true
            passengerVM.attach(homeVM: homeVM)

            // 3. Tạo booking + revalidate
            let ok = await passengerVM.createBooking(selectVM: selectVM)

            if passengerVM.showBookingFailedPopup {
                isPreBookingLoading = false
                return
            }

            // 4. ✅ Lấy giá lần đầu qua SUMMARY thay vì recalcAndPostPriceDetails
            await passengerVM.fetchBookingSummaryAndApplyPrice()

          //  isPreBookingLoading = false
            // 5. Điều hướng sang Passenger khi pre-booking thành công
            bookingRouter.path.append(.passengerInfo)
        }
    }
    
}
