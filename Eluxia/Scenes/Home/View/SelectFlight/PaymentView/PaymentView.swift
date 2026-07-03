

import SwiftUI

private enum UI_PM {
    static let hInset: CGFloat = 20
    static let colWidth: CGFloat = 370
    static let cardSize = CGSize(width: 370, height: 176)
    static let bannerHeight: CGFloat = 290
    static let cardOverlap: CGFloat = 200
    static let topBarHeightApprox: CGFloat = 40
    static let spacingUnderBanner: CGFloat = 8
}

struct PaymentView: View {
    @EnvironmentObject var bookingRouter: BookingRouter
    @EnvironmentObject var passengerVM: PassengerInfoViewModel
    @EnvironmentObject var selectVM: SelectFlightViewModel
    @EnvironmentObject var bookingConfirmation: BookingConfirmationViewModel
    @EnvironmentObject var homeVM: HomeViewModel
    @Environment(\.presentationMode) private var presentationMode
    @State private var isProcessingBackToEdit = false

    private var isRoundTrip: Bool { selectVM.selectedReturnFlight != nil }
    
    // Handle PayPal URL and payment status
    @State private var paymentFailedSheetIsPresented = false
    @State private var isBookingConfirmationSheetPresented = false
    // ✅ NEW: sheet khi hết thời gian thanh toán
    @State private var isPaymentTimeoutSheetPresented = false
    // ✅ NEW: Confirm leave payment sheet
    @State private var showLeavePaymentConfirmSheet = false
    
    // State LA:
    @State private var showLanguageCurrencySheet = false
    @State private var selectedLanguage = "EN"
    @State private var selectedCurrency = "USD"
    @State private var selectedLanguageCode = "en"
    //
    private var isPaymentProcessing: Bool {
        passengerVM.isCheckingPaymentStatus ||
        passengerVM.paymentCheckoutState == .loading
    }
    

    var body: some View {
           
        ZStack(alignment: .top) {
            Color(hex: "#F7F6FA").ignoresSafeArea()

            VStack(spacing: 0) {

                // =========================
                // HEADER (BANNER)
                // =========================
                AppHeaderView(
                    title: "Payment",
                    height: 290,
                    onBack: {
                       // bookingRouter.path.removeLast()
                        handleBack()
                    },
                    onLangTap: {
                        showLanguageCurrencySheet = true
                    }
                )
                .clipped()
                .ignoresSafeArea(edges: .top)
                .frame(height: UI_PM.bannerHeight)

                // =========================
                // CONTENT SCROLL
                // =========================
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 16) {

                        // spacer giống pattern Passenger screen
                       // Color.clear.frame(height: 20)

                        // ===== SECTION WRAPPER =====
                        VStack(spacing: 16) {

                            HStack {
                                Spacer(minLength: 0)
                                ContactInformationPaymentSection()
                                    .environmentObject(passengerVM)
                                    .frame(maxWidth: UI_PM.colWidth)
                                Spacer(minLength: 0)
                            }

                            HStack {
                                Spacer(minLength: 0)
                                PassengersPaymentSection()
                                    .environmentObject(passengerVM)
                                    .frame(maxWidth: UI_PM.colWidth)
                                Spacer(minLength: 0)
                            }

                            HStack {
                                Spacer(minLength: 0)

                                CardPaymentSection(onTimeout: {

                                    // 🔥 1. ĐÁNH SIGNAL HUỶ WEBVIEW
                                    passengerVM.shouldDestroyPaymentWebView = true

                                    // 🔥 2. đóng sheet ngay
                                    passengerVM.showAcledaSheet = false
                                    passengerVM.showPayPalSheet = false

                                    // 🔥 3. delay 1 frame để SwiftUI remove WebView thật sự
                                    DispatchQueue.main.async {
                                        isPaymentTimeoutSheetPresented = true
                                    }
                                })
                                .environmentObject(passengerVM)
                                .frame(maxWidth: UI_PM.colWidth)

                                Spacer(minLength: 0)
                            }

                            HStack {
                                Spacer(minLength: 0)
                                PriceDetailsSection(priceSource: .viewModel)
                                    .environmentObject(passengerVM)
                                    .frame(maxWidth: UI_PM.colWidth)
                                Spacer(minLength: 0)
                            }

                            // =========================
                            // PAY BUTTON
                            // =========================
                            HStack {
                                Spacer(minLength: 0)

                                PrimaryCTAButton(
                                    title: "Pay now",
                                    action: {
                                        Task { @MainActor in
                                            await passengerVM.ensureCheckoutAndOpenPayment()
                                        }
                                    },
                                    backgroundColor: Color(hex: "#F59E0B")
                                )
                                .frame(width: UI_PM.colWidth)
                                .buttonStyle(PlainButtonStyle())
                                .disabled(passengerVM.paymentCheckoutState == .loading)
                                
                                Spacer(minLength: 0)
                            }
                            .padding(.top, 8)
                            .padding(.bottom, safeBottomInset())

                            Spacer(minLength: 120)
                        }
                        .padding(.horizontal, UI_PM.hInset)
                        .frame(maxWidth: .infinity)
                    }
                }
                .allowsHitTesting(!isPaymentProcessing)
                .disabled(isPaymentProcessing)
            }

            // =========================
            // FLOATING CARDS OVERLAY
            // =========================
            let items = selectVM.selectedCardsForPassenger()

            if !items.isEmpty {
                HStack {
                    Spacer(minLength: 8)

                    SelectedUpPriceCarousel(
                        items: items,
                        context: .yourFlight,
                        maxCardWidth: 340,
                        onViewDetails: { selected in
                            openDetails(for: selected)
                        },
                        showLegChip: isRoundTrip
                    )
                    .padding(.horizontal, 0)

                    Spacer(minLength: 8)
                }
                .padding(.top, UI_PM.bannerHeight - 200)
                .zIndex(999)
            }

            // =========================
            // LOADING OVERLAY
            // =========================
            if passengerVM.isCheckingPaymentStatus ||
                passengerVM.paymentCheckoutState == .loading {

                FullscreenLoadingView(
                    message: "Payment processing…",
                    subtitle: ""
                )
                .ignoresSafeArea()
                .allowsHitTesting(true)
                .transition(.opacity)
                .zIndex(100000)
            }

            // =========================
            // BOOKING CONFIRM SHEET
            // =========================
            if isBookingConfirmationSheetPresented {
                BookingConfirmationSheetView(
                    isPresented: $isBookingConfirmationSheetPresented
                )
                .environmentObject(bookingConfirmation)
                .transition(.move(edge: .bottom).combined(with: .opacity))
                .zIndex(20)
            }

            // =========================
            // FLIGHT DETAILS OVERLAY
            // =========================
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
                .zIndex(20_000)
                .allowsHitTesting(true)
            }
        }
        
        
        .onAppear {
            // case handle QRCode:
           
            
            //
            print(">>> confirmBookingState =", passengerVM.confirmBookingState)
            passengerVM.shouldDestroyPaymentWebView = false
            
            Task { @MainActor in
                switch passengerVM.paymentEntrySource {

                case .fromPassengerSubmit:
                    // ✅ Data passenger đã có sẵn
                  //  await passengerVM.recalcBookingFee()
                    print("CALL AGAIN SUMMARY GET DATA ")
                    await passengerVM.fetchBookingSummaryAndApplyPrice()

                case .resumeFromMyBooking:
                    // 🔥 BẮT BUỘC hydrate lại data cho payment
                    guard let bid = passengerVM.bookingId else {
                        assertionFailure("Missing bookingId on resume payment")
                        return
                    }

                   // hoặc API hydrate payment

                    // 2️⃣ Restore ticket từ PassengerInfoViewModel nếu nil
                     selectVM.restoreSelectedTicketsIfNeeded(passengerVM: passengerVM)
                   
                case .none:
                    assertionFailure("PaymentView opened without entry source")
                }
            }
        }

        .onChange(of: passengerVM.confirmBookingState) { newState in
            print("[PaymentView] confirmBookingState changed -> \(newState)")
            switch newState {
            case .success(let confirmedData):
                print("Booking confirmed: \(confirmedData)")
                passengerVM.bookingconfirmTitle = "Booking confirmation"
                bookingRouter.path.append(.bookingConfirmation("Booking confirmation"))
            case .error(let msg):
                print("Booking confirmation failed: \(msg)")
                passengerVM.toast("Booking confirmation failed.")
            default:
                break
            }
        }
      
        
        .sheet(
            isPresented:
            $passengerVM.showAcledaSheet
        ) {

            if let html =
                passengerVM.acledaHTML {

                AcledaPaymentWebView(
                    html: html
                )
                .ignoresSafeArea()
            }
        }
        .sheet(isPresented: $passengerVM.showPaymentWebView) {

            if let url = passengerVM.paymentURL {

                PaymentURLWebView(
                    url: url
                )
                .environmentObject(passengerVM)
                .ignoresSafeArea()

            }

        }
        
//        .sheet(isPresented: $passengerVM.showPayPalSheet) {
//
//            if let url = passengerVM.lastPaymentApprovalURL {
//
//                SafariView(
//                    url: url,
//                    onDismiss: {
//
//                        passengerVM.showPayPalSheet = false
//                        handlePaymentDismissal()
//
//                    },
//                    onPaymentCompleted: { url in
//
//                        passengerVM.showPayPalSheet = false
//                        handlePaymentCompleted(url: url)
//
//                    }
//                )
//                .ignoresSafeArea()
//            }
//        }
        
        
        .sheet(isPresented: $showLanguageCurrencySheet) {
            LanguageCurrencyBottomSheetView(
                isPresented: $showLanguageCurrencySheet,
                selectedLanguage: $selectedLanguage,
                selectedCurrency: $selectedCurrency,
                selectedLanguageCode: $selectedLanguageCode
            )
        }
        
        .onReceive(NotificationCenter.default.publisher(for: .didReceivePaymentCallback)) { notif in
                    if let url = notif.object as? URL {
                        handlePaymentCallback(url: url)
                    }
                }
       
        // ✅ NEW: PriceUpdatedSheet cho case E1300106 / E1400201
              .overlay(
                  PriceUpdatedSheet(
                      isPresented: Binding(
                          get: { passengerVM.showPriceUpdatedSheet },
                          set: { passengerVM.showPriceUpdatedSheet = $0 }
                      ),
                      previousPriceText: passengerVM.priceUpdatedPreviousText,
                      priceDiffText: passengerVM.priceUpdatedDiffText,
                      newPriceText: passengerVM.priceUpdatedNewText,
                      onConfirmNewPrice: {
                          guard let ctx = passengerVM.lastFareChangeContext else {
                              passengerVM.showPriceUpdatedSheet = false
                              return
                          }

                          switch ctx {
                          case .passengerInfo:
                              // Case E1300106 → recalc lại giá + để user Next lần nữa
                              Task { @MainActor in
                                  await passengerVM.recalcAndCalculateFeeUC()
                                  passengerVM.showPriceUpdatedSheet = false
                              }

                          case .checkout:
                              // Case E1400201 → recalc fee + mở lại checkout PayPal
                              Task { @MainActor in
                                  passengerVM.isHandlingFareChange = false
                                  await passengerVM.recalcBookingFee()
                                  passengerVM.showPriceUpdatedSheet = false
                                  await passengerVM.ensureCheckoutAndOpenPayment()
                              }
                          }
                      },
                      onBackToSelection: {
                          // User chọn quay lại chọn flight
                          passengerVM.showPriceUpdatedSheet = false
                          // 🟢 FIX
                            passengerVM.resetForNewTrip()
                          
                         // homeVM.shouldReloadSelectFlightAfterError = true

                          // Pop về đúng SelectFlightView
                          while let last = bookingRouter.path.last {
                              if case .selectFlight = last {
                                  break
                              } else {
                                  bookingRouter.path.removeLast()
                              }
                          }
                          homeVM.shouldReloadSelectFlightAfterError = true
                          // 🟢 FIX
                          homeVM.shouldReloadDepartOnAppear = true

                         
                      }
                  )
                  .zIndex(22_000)   // cao hơn các overlay khác
              )
        
        // ✅ GẮN PaymentFailedSheet ĐÚNG CÁCH BẰNG overlay
        
        .overlay(
            Group {
                // Sheet cho lỗi thanh toán (PayPal fail, v.v.)
                if passengerVM.isHandlingFareChange == false {
                    
                    PaymentFailedSheet(
                        isPresented: $passengerVM.showPaymentFailedPopup,
                        onRetry: {
                            print("Retrying payment...")
    
                            withAnimation(.easeInOut) {
                                   passengerVM.showPaymentFailedPopup = false
                               }
                        },
                        onCancel: {
                            print("Payment canceled.")

                            goBackToMyBookings()
                        }
                    )
                }
               
                // ✅ NEW: Sheet khi hết thời gian thanh toán
                if isPaymentTimeoutSheetPresented {
                    FlightBookingFailedSheet(
                        isPresented: $isPaymentTimeoutSheetPresented,
                        onBackToSelectFlight: {
                            // 👉 Logic quay về màn Select Flight:
                            // tuỳ router của bạn, tạm cho pop về 1-2 step:
                            isPaymentTimeoutSheetPresented = false
                            // nếu có case .selectFlight: có thể set path về [.selectFlight]
                            // 🔥 Clear toàn bộ trip cũ
                            passengerVM.resetForNewTrip()
                            // 🟢 FIX
                            homeVM.shouldReloadDepartOnAppear = true
                            
                            homeVM.shouldReloadSelectFlightAfterError = true
                        
                            // 🔥 FIX HERE: tạo path mới với SelectFlightViewModel
                      
                                       bookingRouter.path = [
                                           .selectFlight(vm: selectVM)   // 🔥 DÙNG selectVM hiện tại
                                       ]
                           
                          
                        }
                        ,
                        titleOverride: "Payment time expired",
                        subtitleOverride: "Your payment session has expired for security reasons. Please select your flight again to complete your purchase. The seat availability and fare may have changed."
                    )
                }
                
                // 🔹 Fullscreen loading khi xử lý Leave Payment (notify + revalidate)
                if isProcessingBackToEdit {
                    FullscreenLoadingView(message: "Processing…", subtitle: "Please wait while we validate your booking")
                       
                        .transition(.opacity)
                        .zIndex(40_000) // cao hơn LeavePaymentConfirmSheet
                }
                
                if passengerVM.showPaymentInfoSheet {
                    PaymentInfoSheet(
                        isPresented: $passengerVM.showPaymentInfoSheet,
                        title: passengerVM.paymentInfoTitle,
                        subtitle: passengerVM.paymentInfoSubtitle,
                        buttonTitle: "OK",
                        onOK: {
                            print("Payment info acknowledged")
                        }
                    )
                    .zIndex(25_000)
                }
                // E1400108 || E1400208
                
                if passengerVM.showPaymentNoticeSheet {

                    PaymentNoticeSheet(
                        isPresented: $passengerVM.showPaymentNoticeSheet,
                        title: passengerVM.paymentNoticeTitle,
                        subtitle: passengerVM.paymentNoticeSubtitle
                    )
                    .zIndex(26_000)
                }
                
                if passengerVM.showPaymentOrderInvalidSheet {

                    FlightBookingFailedSheet(
                        isPresented: $passengerVM.showPaymentOrderInvalidSheet,
                        onBackToSelectFlight: {

                            passengerVM.showPaymentOrderInvalidSheet = false

                            if !bookingRouter.path.isEmpty {

                                bookingRouter.path.removeLast()
                                bookingRouter.path.append(.passengerInfo)

                            } else if presentationMode.wrappedValue.isPresented {

                                presentationMode.wrappedValue.dismiss()
                            }
                            
                        },
                        titleOverride: "Payment Error",
                        subtitleOverride: "Order not valid. Please return to the Contact & Passenger screen.",
                        buttonTitle: "Back"
                    )
                    .zIndex(27_000)
                }
                
                if passengerVM.showPaymentCreationFailedSheet {

                    FlightBookingFailedSheet(
                        isPresented: $passengerVM.showPaymentCreationFailedSheet,
                        onBackToSelectFlight: {

                            withAnimation(.easeInOut) {
                                passengerVM.showPaymentCreationFailedSheet = false
                            }
                        },
                        titleOverride: "Payment creation failed",
                        subtitleOverride: "We are unable to create your payment at the moment. Please try again or use another payment method.",
                        buttonTitle: "Retry"
                    )
                    .zIndex(28_000)
                }
                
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
                

                // ===== ✅ NEW: LEAVE PAYMENT CONFIRM =====
                       LeavePaymentConfirmSheet(
                           isPresented: $showLeavePaymentConfirmSheet,
                           onBackToEdit: {
                               handleBackToEdit()
                           },
                           onStayOnPayment: {
                               // ❗ KHÔNG làm gì
                               // Popup đóng là xong
                           }
                       )
                       .zIndex(30_000)
                
             
            }
        )
        // ❌ ĐÃ BỎ: .overlay(detailsOverlay) (không dùng nữa)
        .navigationBarBackButtonHidden(true)
        .toolbar(.hidden, for: .navigationBar)
    }

    // ✅ NEW: HANDLE
    func handlePaymentDismissal() {

    
    }

    func handlePaymentCompleted(url: URL) {
         // Extract transaction ID or other parameters from the URL
         if let transactionId = url.queryParameters?["transactionId"] {
             // Call the API to verify payment status
             verifyPaymentStatus(transactionId: transactionId)
         }
        else {
           print("Failed to get transaction ID from PayPal response.")
       }
        
     }
    func verifyPaymentStatus(transactionId: String) {
          
        Task { @MainActor in
          
            await passengerVM.watchPaymentStatusUntilExpiredAndConfirm()
        }
        
       }
    
   
    
    // MARK: - Actions

    private func handleBack() {
        // ❗ Không pop navigation ngay
        // ❗ Luôn show confirm sheet
        withAnimation(.easeInOut) {
            showLeavePaymentConfirmSheet = true
        }
    }
   
    @MainActor
    private func handleBackToEdit() {

        Task { @MainActor in

            isProcessingBackToEdit = true

            defer {
                isProcessingBackToEdit = false
            }

            print("🚀 STEP 1: backToEdit")

            let notifyOK =
                await passengerVM.notifyLeavePaymentSupportFee()

            print("STEP 1 RESULT =", notifyOK)

            guard notifyOK else {
                print("🛑 STOP AT STEP 1")
                return
            }

            print("🚀 STEP 2: revalidate")

            let revalidateOK =
                await passengerVM.revalidateAndCache()

            print("STEP 2 RESULT =", revalidateOK)

            guard revalidateOK else {
                print("🛑 STOP AT STEP 2")
                return
            }

            print("🚀 STEP 3: fetch summary")

            await passengerVM.fetchBookingSummaryAndApplyPrice()

            passengerVM.isContactSaved = true

            print("✅ ALL SUCCESS")

            if !bookingRouter.path.isEmpty {

                bookingRouter.path.removeLast()
                bookingRouter.path.append(.passengerInfo)

            } else if presentationMode.wrappedValue.isPresented {

                presentationMode.wrappedValue.dismiss()
            }
        }
    }
    
    
    @MainActor
    private func goBackToMyBookings() {
        // đóng popup nếu còn
        passengerVM.showPaymentFailedPopup = false
        isPaymentTimeoutSheetPresented = false
        // clear trip state
        passengerVM.resetForNewTrip()

        // clear navigation stack
        bookingRouter.path.removeAll()

        // switch tab
        NotificationCenter.default.post(
            name: .goToMyBookingsTab,
            object: nil
        )
    }
    
    // [NEW] --- Handle PayPal / Payment callback URL:
    
    @MainActor
    func handlePaymentCallback(url: URL) {

        let components = URLComponents(
            url: url,
            resolvingAgainstBaseURL: false
        )

        let status = components?
            .queryItems?
            .first(where: { $0.name == "status" })?
            .value?
            .lowercased()

        print("🔥 ACLEDA STATUS =", status ?? "nil")
        print("🔥 CALLBACK URL =", url.absoluteString)

        switch status {

        case "success":

            passengerVM.showAcledaSheet = false
            passengerVM.isCheckingPaymentStatus = true

            Task { @MainActor in
                
                // luôn sync trước
                print("🚀 CALL SYNC PAYMENT")
                await passengerVM.cancelCurrentPayment()

                try? await Task.sleep(
                    for: .seconds(10)
                )
                print("🚀 START WATCH PAYMENT")
                await passengerVM.watchPaymentStatusUntilExpiredAndConfirm()
            }

        case "cancel",
             "fail",
             "failed":

            passengerVM.showAcledaSheet = false

            print("🚨 CALL CANCEL PAYMENT API")

            Task {
                // luôn sync trước
                print("🚀 CALL SYNC PAYMENT")
                await passengerVM.cancelCurrentPayment()

                try? await Task.sleep(
                    for: .seconds(10)
                )
                
                print("🚀 START WATCH PAYMENT")

                         // cancel/fail cũng watch để lấy trạng thái cuối từ server
                await passengerVM.watchPaymentStatusUntilExpiredAndConfirm()
                
            }

        default:

            print("⚠️ Unknown callback status")
        }
    }
    
    // MARK: - Helpers
    private func safeTopInset() -> CGFloat {
        UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .first?.windows.first?.safeAreaInsets.top ?? 0
    }

    private func safeBottomInset() -> CGFloat {
        UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .first?.windows.first?.safeAreaInsets.bottom ?? 0
    }

    private func openDetails(for selected: SelectedCard) {
       
        if let leg = selected.leg {
            let flight: FlightItem? = (leg == .depart) ? selectVM.selectedDepartFlight
                                                       : selectVM.selectedReturnFlight
            let isNil = (flight == nil)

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
