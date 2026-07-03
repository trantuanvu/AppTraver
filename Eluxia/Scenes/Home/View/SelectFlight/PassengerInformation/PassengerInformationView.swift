

import SwiftUI

// MARK: - UI constants
private enum UIConst {
    static let hInset: CGFloat = 20
    static let colWidth: CGFloat = 370
    static let cardSize = CGSize(width: 370, height: 176)
    static let bannerHeight: CGFloat = 290
    static let cardHeight: CGFloat = 176
}

// MARK: - View
struct PassengerInformationView: View {
    @EnvironmentObject var bookingRouter: BookingRouter
    @EnvironmentObject var homeVM: HomeViewModel
    @EnvironmentObject var selectVM: SelectFlightViewModel
    @EnvironmentObject var appRouter: AppRouter
    @EnvironmentObject var passengerVM: PassengerInfoViewModel
    @EnvironmentObject var toastManager: ToastManager
    @EnvironmentObject var userSession: UserSession
    private var isRoundTrip: Bool { selectVM.selectedReturnFlight != nil }

    @State private var shouldNavigateOnSuccess: Bool = false
    @State private var showPriceDetailsSheet: Bool = false
    // State LA:
    @State private var showLanguageCurrencySheet = false
    @State private var selectedLanguage = "EN"
    @State private var selectedCurrency = "USD"
    @State private var selectedLanguageCode = "en"
    
    private var isSaving: Bool {
        if case .loading = passengerVM.submitPassengersState { return true }
        return false
    }

    var body: some View {
        ZStack(alignment: .top) {
            Color(hex: "#F7F6FA").ignoresSafeArea()

            // ===== Banner + Nội dung (giống pattern SelectFlightView) =====
            VStack(spacing: 0) {
                AppHeaderView(
                    title: "Passenger information",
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
                .frame(height: UIConst.bannerHeight)
              
                // Nội dung scroll bên dưới
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 16) {
                        // Chừa khoảng trống cho card nổi phía trên
                      //  Color.clear.frame(height: 20)
                        // 👉 CỘT CHUNG giống SelectFlightView (rộng 340, căn giữa)
                        VStack(spacing: 16) {
                            // 1) Contact
                            Group {

                                ContactInformationSectionWrapper()
                                    .environmentObject(passengerVM)
                                    .environmentObject(bookingRouter)
                                    .environmentObject(appRouter)
                            }

                            // 2) Passenger info
                            PassengerInformationSection()
                                .environmentObject(homeVM)
                                .environmentObject(passengerVM)

                            // 3) Add-ons
                            AddOnsSection()
                                .environmentObject(passengerVM)
                        }
                      
                        .frame(maxWidth: .infinity)

                        // đáy cho scroll thoáng
                        Color.clear.frame(height: 40)
                    }
                    .padding(.horizontal, UIConst.hInset)
                    .frame(maxWidth: .infinity, alignment: .center)
                    
                }
               
                // ===== Fixed bottom: Total + Next CTA (floating rounded card) =====
                HStack(spacing: 12) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Total")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(Color(hex: "#0F1330"))
                        Text(PriceUtils.formatPrice(
                            currencyCode: passengerVM.priceCurrency,
                            amount: passengerVM.priceTotalAmount ?? 0
                        ))
                        .font(.system(size: 22, weight: .bold))
                        .foregroundColor(Color(hex: "#0F1330"))
                    }
                    .contentShape(Rectangle())
                    .onTapGesture {
                        passengerVM.isPriceExpanded = true
                        showPriceDetailsSheet = true
                    }

                    Spacer(minLength: 12)

                    PrimaryCTAButton(title: "Next") { handleContinue() }
                        .frame(width: 140)
                        .disabled(isSaving)
                        .opacity(isSaving ? 0.6 : 1.0)
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 16)
                .background(
                    RoundedRectangle(cornerRadius: 24, style: .continuous)
                        .fill(Color.white)
                        .shadow(color: Color.black.opacity(0.1), radius: 8, x: 0, y: 4)
                )
                .padding(.horizontal, UIConst.hInset)
                .padding(.top, 8)
                .padding(.bottom, 10)
            }
            // ===== CARD NỔI giống SelectFlightView =====
            .overlay(alignment: .top) {
                let items = selectVM.selectedCardsForPassenger()
               
                if !items.isEmpty {
                    HStack {
                     
                        Spacer(minLength: 8)

                        SelectedUpPriceCarousel(
                            items: items,
                            context: .passengerInfo,
                            maxCardWidth: 340,
                            onViewDetails: { selected in
                                openDetails(for: selected)
                            },
                            showLegChip: isRoundTrip
                        )

             
                        .padding(.horizontal, 0)

                        Spacer(minLength: 8)
                    }
                    // vị trí card trong vùng banner (giống cách tính bên SelectFlight)
                    .padding(.top, UIConst.bannerHeight - 200)
                    .zIndex(9_999)
                }
            }

            if isSaving {
                FullscreenLoadingView(message: "Processing your booking.", subtitle: "Please wait while we secure your flight")
                    .transition(.opacity)
                    .zIndex(10_000)
            }
            
            if passengerVM.isCheckingFeeChanged {
                FullscreenLoadingView(
                    message: "Updating price",
                    subtitle: "Checking latest fare information"
                )
                .transition(.opacity)
                .zIndex(11_000)
            }
        }

        // ===== Sheets =====
        .overlay(
            sheetOverlay()
                .allowsHitTesting(passengerVM.activeSheet != .none)
        )
        .navigationBarBackButtonHidden(true)
        .toolbar(.hidden, for: .navigationBar)
        
        .onAppear {
        
          // passengerVM.attach(selectVM: selectVM)
            passengerVM.attach(homeVM: homeVM)
            print("✈️ departureDate =", passengerVM.departureDate as Any)
            print("✈️ returnDate =", passengerVM.returnDate as Any)
           
            Task {
                // Nếu chưa pre-booking từ YourFlightView → fallback gọi ở đây
                if passengerVM.hasInitialBooking == false {
                    let ok = await passengerVM.createBooking(selectVM: selectVM)
                    if ok && !passengerVM.showBookingFailedPopup {
                        await passengerVM.fetchBookingSummaryAndApplyPrice()
                    }
                }
            
            }
            
            // Check Restore Path when Sigin
            guard userSession.isLoggedIn else { return }

            Task {
                await passengerVM.fetchContactHistory()
                await passengerVM.fetchUserProfile()
               
            }
        }

        .onChange(of: selectVM.selectedDepartCard) { newValue, _ in
            passengerVM.setDepartureDate(fromDepartCard: newValue)
        }
        
        .overlay(detailsOverlay)
        .overlay(priceDetailsSheetOverlay)
        
        // ===== Price Updated Sheet (fare changed) =====
        .overlay(
            PriceUpdatedSheet(
                isPresented: Binding(
                    get: { passengerVM.showPriceUpdatedSheet },
                    set: { passengerVM.showPriceUpdatedSheet = $0 }
                ),
                previousPriceText: passengerVM.priceUpdatedPreviousText,
                priceDiffText: passengerVM.priceUpdatedDiffText,
                newPriceText: passengerVM.priceUpdatedNewText,

                // ---- USER CHỌN “CONTINUE WITH NEW PRICE” ----
                onConfirmNewPrice: {
                    guard let ctx = passengerVM.lastFareChangeContext else {
                        passengerVM.showPriceUpdatedSheet = false
                        return
                    }

                    switch ctx {

                    case .passengerInfo:
                        // Case E1300106 → recalc lại giá + cho user ấn Next lần 2
                        Task { @MainActor in
                            await passengerVM.recalcAndCalculateFeeUC()
                            passengerVM.showPriceUpdatedSheet = false
                        }

                    case .checkout:
                        // Case E1400201 → recalc fee + mở checkout lại
                        Task { @MainActor in
                            await passengerVM.recalcBookingFee()
                            passengerVM.showPriceUpdatedSheet = false
                            await passengerVM.ensureCheckoutAndOpenPayment()
                        }
                    }
                },

                // ---- USER CHỌN “BACK TO FLIGHT SELECTION” ----
                onBackToSelection: {
                    print("SHOW BACK TO SELECTFLIGHT 1")
                    passengerVM.showPriceUpdatedSheet = false
                    homeVM.shouldReloadSelectFlightAfterError = true
                    while let last = bookingRouter.path.last {
                        if case .selectFlight = last {
                            break
                        } else {
                          
                            if !bookingRouter.path.isEmpty {
                                bookingRouter.path = Array(bookingRouter.path.dropLast())
                      
                            }
                        }
                    }
                }
            )
            .zIndex(22_000)      // cao hơn loading/other sheet
        )

        // Popup khi API tạo booking fail
        .overlay(
            FlightBookingFailedSheet(
                isPresented: Binding(
                    get: { passengerVM.showBookingFailedPopup },
                    set: { passengerVM.showBookingFailedPopup = $0 }
                ),

                onBackToSelectFlight: {
                    // 🔥 ADD THIS
                    print("SHOW BACK TO SELECTFLIGHT 2")
                       homeVM.shouldReloadDepartOnAppear = true
                       homeVM.shouldReloadSelectFlightAfterError = true
                       passengerVM.resetForNewTrip()
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) {
                       // bookingRouter.path.append(.selectFlight(vm: selectVM))
                        bookingRouter.path.removeAll()
                    
                      bookingRouter.path.append(.selectFlight(vm: selectVM))
                 
                    }
                    
                   }
                ,
                titleOverride: passengerVM.failedBannerTitle,
                subtitleOverride: passengerVM.failedBannerSubtitle,
                errors: passengerVM.bookingFailedErrors
            )
            .zIndex(20_000)
        )
        .overlay(
            Group {

                if passengerVM.showBookingStatusChangedSheet {

                    FlightBookingFailedSheet(
                        isPresented: $passengerVM.showBookingStatusChangedSheet,
                        onBackToSelectFlight: {

                            passengerVM.showBookingStatusChangedSheet = false

                            passengerVM.resetForNewTrip()

                            homeVM.shouldReloadDepartOnAppear = true
                            homeVM.shouldReloadSelectFlightAfterError = true

                            bookingRouter.path = [
                                .selectFlight(vm: selectVM)
                            ]
                        },
                        titleOverride: passengerVM.bookingStatusChangedTitle,
                        subtitleOverride: passengerVM.bookingStatusChangedSubtitle
                    )
                    .zIndex(27_000)
                }
            }
        )
        // Điều hướng chỉ khi submitPassengersState = .success
        .onChange(of: passengerVM.submitPassengersState) { _, newState in
            print("PATH CHANGED:", newState)
            switch newState {
            case .success:
                if shouldNavigateOnSuccess {
                    shouldNavigateOnSuccess = false
                    bookingRouter.path.append(.payment)
                }
            case .error:
                shouldNavigateOnSuccess = false
            default:
                break
            }
        }
        // 🔥 Gắn toast top cho toàn màn
        .toast(manager: toastManager, position: .top)
        .sheet(isPresented: $showLanguageCurrencySheet) {
            LanguageCurrencyBottomSheetView(
                isPresented: $showLanguageCurrencySheet,
                selectedLanguage: $selectedLanguage,
                selectedCurrency: $selectedCurrency,
                selectedLanguageCode: $selectedLanguageCode
            )
        }
    }

    // MARK: - Sheets

    @ViewBuilder
    private func sheetOverlay() -> some View {
        Group {
            switch passengerVM.activeSheet {
                
            case .passengerHistoryList:
                AnyView(
                    BottomSheetContainer(
                        isPresented: Binding(
                            get: { passengerVM.activeSheet == .passengerHistoryList },
                            set: { passengerVM.activeSheet = $0 ? .passengerHistoryList : .none }
                        ),
                        maxHeight: UIScreen.main.bounds.height * 0.7
                    ) {

                        PassengerHistoryListView(
                            onSelect: { item in
                                // 🔥 chọn passenger → fill data
                                passengerVM.applyPassengerHistory(item)
                                // 🔥 quay về form
                                passengerVM.activeSheet = .passengerInfo
                            },
                            onAddNew: {
                                // 🔥 reset form
                               // passengerVM.resetPassengerModel()
                                passengerVM.activeSheet = .passengerInfo
                            }
                        )
                        .environmentObject(passengerVM)
                    }
                )
                
            case .contactInfo:
                AnyView(
                    BottomSheetContainer(
                        isPresented: Binding(
                            get: { passengerVM.activeSheet == .contactInfo },
                            set: { passengerVM.activeSheet = $0 ? .contactInfo : .none }
                        ),
                        maxHeight: passengerVM.isAreaCodeRequired || passengerVM.isPostalCodeRequired
                            ? UIScreen.main.bounds.height * 0.98
                            : UIScreen.main.bounds.height * 0.85
                    ) {
                        ContactInformationView(
                            isPresented: Binding(
                                get: { passengerVM.activeSheet == .contactInfo },
                                set: { passengerVM.activeSheet = $0 ? .contactInfo : .none }
                            )
                        )
                        .environmentObject(passengerVM)
                        .environmentObject(homeVM)
                    }
                )

            case .titlePicker:
                AnyView(
                    BottomSheetContainer(
                        isPresented: Binding(
                            get: { passengerVM.activeSheet == .titlePicker },
                            set: { passengerVM.activeSheet = $0 ? .titlePicker : .none }
                        ),
                        maxHeight: UIScreen.main.bounds.height * 0.35
                    ) {
                        TitlePickerView()
                            .environmentObject(passengerVM)
                    }
                )

            case .areaCodePicker:
                AnyView(
                    BottomSheetContainer(
                        isPresented: Binding(
                            get: { passengerVM.activeSheet == .areaCodePicker },
                            set: { passengerVM.activeSheet = $0 ? .areaCodePicker : .none }
                        ),
                        maxHeight: UIScreen.main.bounds.height * 0.85
                    ) {
                        UnifiedCountryPickerView(
                            kind: .areaCode,
                            returnSheet: .contactInfo,
                            titleOverride: "Country code"
                        )
                        .environmentObject(passengerVM)
                    }
                )

            case .extraBaggage:
                AnyView(extraBaggageSheetView())

            case .seatSelection:
                AnyView(
                    BottomSheetContainer(
                        isPresented: Binding(
                            get: { passengerVM.activeSheet == .seatSelection },
                            set: { passengerVM.activeSheet = $0 ? .seatSelection : .none }
                        ),
                        maxHeight: UIScreen.main.bounds.height * 0.8
                    ) {
                        PlaceholderView()
                            .environmentObject(passengerVM)
                    }
                )

            case .mealSelection:
                AnyView(extraMealSheetView())
                
            // 🟢 GỘP NHÓM PASSENGER + DOB/EXPIRY/NATIONALITY/COUNTRY ISSUE
            case .passengerInfo, .dobPicker, .expiryPicker, .nationalityPicker, .countryOfIssuePicker:
                if let slot = passengerVM.editingSlot {
                    AnyView(
                        ZStack {
                            // 1) SHEET FORM PASSENGER LUÔN TỒN TẠI KHI ĐANG Ở NHÓM NÀY
                            BottomSheetContainer(
                                isPresented: Binding(
                                    get: { isPassengerSubSheet(passengerVM.activeSheet) },
                                    set: { show in
                                        if !show {
                                            passengerVM.activeSheet = .none
                                        } else if passengerVM.activeSheet == .none {
                                            passengerVM.activeSheet = .passengerInfo
                                        }
                                    }
                                ),
                                maxHeight: UIScreen.main.bounds.height * 0.90
                            ) {
                                PassengerInformationSheetView(
                                    isPresented: Binding(
                                        get: { isPassengerSubSheet(passengerVM.activeSheet) },
                                        set: { show in
                                            if !show {
                                                passengerVM.activeSheet = .none
                                            } else if passengerVM.activeSheet == .none {
                                                passengerVM.activeSheet = .passengerInfo
                                            }
                                        }
                                    ),
                                    slot: slot
                                )
                                .environmentObject(passengerVM)
                                .environmentObject(homeVM)
                            }

                            // 2) DOB PICKER OVERLAY
                            if passengerVM.activeSheet == .dobPicker {
                                dobPickerOverlay()
                            }

                            // 3) EXPIRY PICKER OVERLAY
                            if passengerVM.activeSheet == .expiryPicker {
                                expiryPickerOverlay()
                            }
                            // 4) NATIONALITY PICKER OVERLAY
                            if passengerVM.activeSheet == .nationalityPicker {
                                BottomSheetContainer(
                                    isPresented: Binding(
                                        get: { passengerVM.activeSheet == .nationalityPicker },
                                        set: { show in
                                            if !show {
                                                passengerVM.activeSheet = .passengerInfo
                                            }
                                        }
                                    ),
                                    maxHeight: UIScreen.main.bounds.height * 0.85
                                ) {
                                    UnifiedCountryPickerView(
                                        kind: .nationality,
                                        returnSheet: .passengerInfo,
                                        titleOverride: "Nationality"
                                    )
                                    .environmentObject(passengerVM)
                                }
                            }

                            // 5) COUNTRY OF ISSUE PICKER OVERLAY
                            if passengerVM.activeSheet == .countryOfIssuePicker {
                                BottomSheetContainer(
                                    isPresented: Binding(
                                        get: { passengerVM.activeSheet == .countryOfIssuePicker },
                                        set: { show in
                                            if !show {
                                                passengerVM.activeSheet = .passengerInfo
                                            }
                                        }
                                    ),
                                    maxHeight: UIScreen.main.bounds.height * 0.85
                                ) {
                                    UnifiedCountryPickerView(
                                        kind: .countryOfIssue,
                                        returnSheet: .passengerInfo,
                                        titleOverride: "Country of issue"
                                    )
                                    .environmentObject(passengerVM)
                                }
                            }
                        }
                    )
                } else {
                    AnyView(EmptyView())
                }

            case .none:
                AnyView(EmptyView())
            }
        }
    }

    private func safeBottomInset() -> CGFloat {
        UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .first?.windows.first?.safeAreaInsets.bottom ?? 0
    }
    
    // MARK: - Details overlay (giống YourFlightView)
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
                .zIndex(30_000)
                .allowsHitTesting(true)
            } else {
                EmptyView()
            }
        }
    }
    
    // MARK: - Price details bottom sheet
    @ViewBuilder
    private var priceDetailsSheetOverlay: some View {
        BottomSheetContainer(
            isPresented: $showPriceDetailsSheet,
            maxHeight: UIScreen.main.bounds.height * 0.5
        ) {
            ScrollView(showsIndicators: false) {
                PriceDetailsSection(priceSource: .viewModel)
                    .environmentObject(passengerVM)
                    .padding(.horizontal, 16)
                    .padding(.top, 8)
                    .padding(.bottom, 16)
            }
        }
    }

    // MARK: - Add-on shared route info
    private struct AddOnRoute {
        let isRoundTrip: Bool
        let departCode: String
        let departCity: String
        let returnCode: String
        let returnCity: String
        let departLogo: String
        let returnLogo: String
    }

    private var addOnRoute: AddOnRoute {
        let dep = selectVM.selectedDepartTicket
        let ret = selectVM.selectedReturnTicket
        return AddOnRoute(
            isRoundTrip: ret != nil,
            departCode: "\(dep?.departCode ?? "") ✈︎ \(dep?.arriveCode ?? "")",
            departCity: "(\(dep?.departCity ?? "") - \(dep?.arriveCity ?? ""))",
            returnCode: "\(ret?.departCode ?? "") ✈︎ \(ret?.arriveCode ?? "")",
            returnCity: "(\(ret?.departCity ?? "") - \(ret?.arriveCity ?? ""))",
            departLogo: dep?.iconLink ?? "airline_logo_placeholder",
            returnLogo: ret?.iconLink ?? "airline_logo_placeholder"
        )
    }

    // MARK: - Extra baggage sheet
    private func extraBaggageSheetView() -> some View {
        let r = addOnRoute
        return BottomSheetContainer(
            isPresented: Binding(
                get: { passengerVM.activeSheet == .extraBaggage },
                set: { passengerVM.activeSheet = $0 ? .extraBaggage : .none }
            ),
            maxHeight: UIScreen.main.bounds.height * 0.95
        ) {
            ExtraBaggageView(
                onClose: { passengerVM.activeSheet = .none },
                isRoundTrip: r.isRoundTrip,
                departRoute: (code: r.departCode, city: r.departCity),
                returnRoute: r.isRoundTrip ? (code: r.returnCode, city: r.returnCity) : nil,
                departLogoName: r.departLogo,
                returnLogoName: r.isRoundTrip ? r.returnLogo : nil
            )
            .environmentObject(passengerVM)
        }
    }
    
    // MARK: - Extra meal sheet
    private func extraMealSheetView() -> some View {
        let r = addOnRoute
        return BottomSheetContainer(
            isPresented: Binding(
                get: { passengerVM.activeSheet == .mealSelection },
                set: { passengerVM.activeSheet = $0 ? .mealSelection : .none }
            ),
            maxHeight: UIScreen.main.bounds.height * 0.95
        ) {
            ExtraMealView(
                onClose: { passengerVM.activeSheet = .none },
                isRoundTrip: r.isRoundTrip,
                departRoute: (code: r.departCode, city: r.departCity),
                returnRoute: r.isRoundTrip ? (code: r.returnCode, city: r.returnCity) : nil,
                departLogoName: r.departLogo,
                returnLogoName: r.isRoundTrip ? r.returnLogo : nil
            )
            .environmentObject(passengerVM)
        }
    }

    // MARK: - Actions

    @ViewBuilder
    private func dobPickerOverlay() -> some View {

        // ===============================
        // 1️⃣ RANGE (NEW ARCH - SOURCE OF TRUTH)
        // ===============================
        if let slot = passengerVM.editingSlot,
           let range = passengerVM.dobRange(for: slot) {

            // ===============================
            // 2️⃣ INITIAL DATE
            // ===============================
            let initialDate: Date = {
                if let parsed = passengerVM.dateFromDDMMYYYY(passengerVM.dob) {
                    let normalized = parsed.normalizedDOBDate()
                    if normalized >= range.min && normalized <= range.max {
                        return normalized
                    }
                }
                return range.max
            }()

            BottomSheetContainer(
                isPresented: Binding(
                    get: { passengerVM.activeSheet == .dobPicker },
                    set: { if !$0 { passengerVM.activeSheet = .passengerInfo } }
                ),
                maxHeight: UIScreen.main.bounds.height * 0.45
            ) {
                DatePickerSheet(
                    title: "Date of birth",
                    initial: initialDate,
                    done: { date in
                        passengerVM.dob = passengerVM.formatDDMMYYYY(date)
                        passengerVM.activeSheet = .passengerInfo
                    },
                    cancel: {
                        passengerVM.activeSheet = .passengerInfo
                    },
                    mode: .dob,
                    overrideMinYear: nil,
                    overrideMaxYear: nil,
                    minDate: range.min,
                    maxDate: range.max
                )
            }

        } else {
            // ===============================
            // 3️⃣ FALLBACK (FIX ERROR “NO RETURN VALUE”)
            // ===============================
            EmptyView()
        }
    }
    

    private func expiryPickerOverlay() -> some View {

        guard let range = passengerVM.expiryRange() else {
            return AnyView(EmptyView())
        }

        let minDate = range.min
        let maxDate = range.max

        let initialDate: Date = {
            if let parsed = passengerVM.dateFromDDMMYYYY(passengerVM.expiryDate) {
                let normalized = parsed.normalizedDOBDate()

                if normalized >= minDate && normalized <= maxDate {
                    return normalized
                }
            }
            return maxDate
        }()

        return AnyView(
            BottomSheetContainer(
                isPresented: Binding(
                    get: { passengerVM.activeSheet == .expiryPicker },
                    set: { show in
                        if !show {
                            passengerVM.activeSheet = .passengerInfo
                        }
                    }
                ),
                maxHeight: UIScreen.main.bounds.height * 0.45
            ) {
                DatePickerSheet(
                    title: "Expiry date",
                    initial: initialDate,
                    done: { date in
                        passengerVM.expiryDate = passengerVM.formatDDMMYYYY(date)
                        passengerVM.activeSheet = .passengerInfo
                    },
                    cancel: {
                        passengerVM.activeSheet = .passengerInfo
                    },
                    mode: .expiry,
                    overrideMinYear: nil,
                    overrideMaxYear: nil,
                    minDate: minDate,
                    maxDate: maxDate
                )
            }
        )
    }

    private func handleContinue() {
        print("Continue tapped")

        let result = passengerVM.validateBeforeNext()

        switch result {
        case .ok:
            // ✅ Đủ cả contact + passenger -> cho submit
            passengerVM.paymentEntrySource = .fromPassengerSubmit 
            shouldNavigateOnSuccess = true
            Task {
                await passengerVM.submitPassengersAndGoToPayment()
            }

        case .missingContactAndPassengers:
            toastManager.show(
                type: .error,
                title: "Incomplete information",
                message: "Please fill in all required contact and passenger details before continuing.",
                duration: 5,
                isError: true
            )
            // Gợi ý mở luôn sheet contact cho user
            withAnimation {
               passengerVM.activeSheet = .contactInfo
                
            }

        case .missingContact:
            toastManager.show(
                type: .error,
                title: "Contact required",
                message: "Please enter contact information before continuing.",
                duration: 5,
                isError: true
            )
            withAnimation {
                passengerVM.activeSheet = .contactInfo
               
            }

        case .missingPassengers:
            toastManager.show(
                type: .error,
                title: "Passenger required",
                message: "Please enter passenger information before continuing.",
                duration: 5,
                isError: true
            )
            // Ở case này để user tự bấm "Add adult 1" nên không ép mở sheet nào
        }
    }

    private func isPassengerSubSheet(_ sheet: PassengerSheet) -> Bool {
        switch sheet {
        case .passengerInfo,
             .dobPicker,
             .expiryPicker,
             .nationalityPicker,
             .countryOfIssuePicker:
            return true
        default:
            return false
        }
    }
    
    // Open details card
    private func openDetails(for selected: SelectedCard) {
        if let leg = selected.leg {
            let flight: FlightItem? = (leg == .depart)
                ? selectVM.selectedDepartFlight
                : selectVM.selectedReturnFlight
            guard let f = flight else { return }
            selectVM.openDetails(for: f)
            return
        }
        if let depT = selectVM.selectedDepartTicket, depT.id == selected.card.id,
           let f = selectVM.selectedDepartFlight {
            selectVM.openDetails(for: f); return
        }
        if let retT = selectVM.selectedReturnTicket, retT.id == selected.card.id,
           let f = selectVM.selectedReturnFlight {
            selectVM.openDetails(for: f); return
        }
        if let f = selectVM.selectedDepartFlight {
            selectVM.openDetails(for: f)
        } else if let f = selectVM.selectedReturnFlight {
            selectVM.openDetails(for: f)
        }
    }
}

// Placeholder (để không phá compile ở nơi khác)
struct PlaceholderView: View {
    @EnvironmentObject var passengerVM: PassengerInfoViewModel
    var body: some View { Text("").padding() }
}

