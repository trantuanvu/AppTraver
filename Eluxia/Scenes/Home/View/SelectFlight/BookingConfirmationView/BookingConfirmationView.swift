

import SwiftUI

struct BookingConfirmationView: View {
    @EnvironmentObject var bookingRouter: BookingRouter
    @EnvironmentObject var passengerVM: PassengerInfoViewModel
    @EnvironmentObject var bookingConfirmationVM: BookingConfirmationViewModel
    @EnvironmentObject var selectVM: SelectFlightViewModel
    @EnvironmentObject var userSession: UserSession
    @EnvironmentObject var appRouter: AppRouter

    @State private var activeFlightVM: ConfirmBookingViewModel? = nil
    @State private var selectedFlight: FlightItemTabDetail? = nil

    var body: some View {
        ZStack {
           // Color(hex: "#F7F6FA").ignoresSafeArea()

            VStack(spacing: 0) {
                // MARK: - HEADER
                headerView
              //  Divider()

                // MARK: - CONTENT
                ScrollView(showsIndicators: false) {
                    LazyVStack(spacing: 16, pinnedViews: []) {

                        // 1. Message section
                        if let status = passengerVM.confirmedBookingInfo?.bookingInfo?.bookingStatus {
                            MessageSectionView(status: status)
                        }

                        // 2. Login / booking list section
                        if !userSession.isLoggedIn {
                            LogInBookingListSectionView()
                        }

                        // 3. Back to My Booking List button
                        if passengerVM.bookingconfirmTitle != "Booking details" {
                            backToMyBookingButton
                                .id(UUID())
                                .zIndex(1002)
                                .allowsHitTesting(true)
                        }

                        // 4. Booking + Contact info
                        if let contactInfo = passengerVM.confirmedBookingInfo?.contactInfo,
                           let bookingInfo = passengerVM.confirmedBookingInfo?.bookingInfo {
                            BookingContactInfoSectionView(
                                contactInfo: contactInfo,
                                bookingInfo: bookingInfo
                            )
                        }

                        // 5. Payment details
                        if let paymentInfo = passengerVM.confirmedBookingInfo?.paymentInfo {
                            PaymentDetailsSectionView(paymentInfo: paymentInfo)
                        }

                        // 6. Flight summary title
                        SectionBookingTitleView(title: "Flight Summary")

                        // 7. Flight summary list (Lazy + id rõ ràng)
                        if let summaries = passengerVM.confirmedBookingInfo?.flightSummary {
                            LazyVStack(spacing: 12) {
                                ForEach(summaries.indices, id: \.self) { idx in

                                    FlightSummaryItemView(
                                        summary: summaries[idx],
                                        index: idx,
                                        onViewDetails: {
                                            selectVM.openDetailsFromBookingConfirmation(
                                                summaries: passengerVM.confirmedBookingInfo?.flightSummary
                                            )
                                        }
                                    )

                                    .fixedSize(horizontal: false, vertical: true) // ✨ giữ layout, render ngay
                                }
                            }
                        }

                        // 8. Passenger information
                        SectionBookingTitleView(title: "Passenger information")
                        if let passengers = passengerVM.confirmedBookingInfo?.passengers {
                            LazyVStack(spacing: 12) {
                                ForEach(passengers.indices, id: \.self) { idx in
                                    PassengerInformationItemView(passenger: passengers[idx])
                                        .fixedSize(horizontal: false, vertical: true) // ✨ render ngay
                                }
                            }
                        }

                        // 9. Price details
                        if let priceDetail = passengerVM.confirmedBookingInfo?.bookingPriceDetail {
                            PriceDetailsSection(
                                priceSource: .bookingConfirmation(priceDetail)
                            )
                            .environmentObject(passengerVM)
                        }

                        // 10. Need help section
                        let orderId = passengerVM.confirmedBookingInfo?.bookingInfo?.orderId ?? ""
                        NeedHelpSectionView(orderId: orderId)
                        
                        // 11. Book another flight
                        bookAnotherFlightButton
                            .id(UUID())
                            .zIndex(1001)
                            .allowsHitTesting(true)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.horizontal, 20)
                 
                    .padding(.bottom, 24)
                    //.allowsHitTesting(true)
                }
                .background(Color.white)
                .scrollDismissesKeyboard(.immediately)
            }
            if selectVM.activeSheet == .details {
                    detailsOverlay
                        .zIndex(1000)
                }
            
        }
        
        .onAppear {
            hideKeyboard()
            selectVM.activeSheet = .none
        }
        
        .contentShape(Rectangle())

        // trong BookingConfirmationView onAppear
       
        // MARK: - FLIGHT DETAIL SHEET
        .sheet(item: $activeFlightVM) { vm in
            FlightDetailTabView(
                flights: vm.detailSegments,
                selectedFlight: $selectedFlight,
                onDone: {
                    activeFlightVM = nil
                }
            )
            
        }

        // MARK: - NAVIGATION
        .navigationBarBackButtonHidden(true)
        .toolbar(.hidden, for: .navigationBar)


        // MARK: - OVERLAY
//        .overlay {
//            detailsOverlay
//                .allowsHitTesting(selectVM.activeSheet == .details)
//        }
    }


    
    private func handleBack() {

        // Nếu đi từ MyBookings
        if passengerVM.bookingconfirmTitle == "Booking details" {

            bookingRouter.path.removeAll()

            appRouter.state = .home
            appRouter.activeTab = .bookings

            return
        }

        // Flow booking bình thường
        if !bookingRouter.path.isEmpty {
            bookingRouter.path.removeLast()
        }
    }
    
    
    // MARK: - BOOK ANOTHER FLIGHT BUTTON
    private var bookAnotherFlightButton: some View {
        Button {
            handleBookAnotherFlight()
        } label: {
            Text("Book another flight")
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .frame(height: 48)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color(hex: "#3A6BB2")) // màu cam giống hình
                )
                .contentShape(Rectangle()) // ⭐ FIX
        }
        .padding(.top, 8)
    }

    private func handleBookAnotherFlight() {
        print("TAP TAP another !!!!")
        // Clear booking stack
        bookingRouter.path.removeAll()

        // Gửi notification để HomeView chuyển tab
       // NotificationCenter.default.post(name: .goToHomeTab, object: nil)
        // Update appRouter state trực tiếp
           appRouter.state = .home
           appRouter.activeTab = .home // hoặc tab bạn muốn
    }

    
    // MARK: - OVERLAY VIEW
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
           // .transition(.move(edge: .bottom).combined(with: .opacity))
            .zIndex(1000)
            //.allowsHitTesting(selectVM.activeSheet == .details)
        }
    }


    
    private var headerView: some View {
        VStack(spacing: 12) {

            // =========================
            // TOP ROW
            // =========================
            HStack {
                Image("bookingheader")
                    .resizable()
                    .scaledToFit()
                    .frame(height: 40) // ❗ fix theo chiều cao, KHÔNG fix width

                Spacer()

                Button(action: {
                    // handle
                }) {
                    HStack(spacing: 6) {
                        Image("globle")
                            .resizable()
                            .frame(width: 16, height: 16)

                        Text("EN | USD")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(Color(hex: "#0F1330"))

                        Image("chevron_down")
                            .resizable()
                            .frame(width: 10, height: 10)
                    }
                    .padding(.horizontal, 10) // ✅ thay vì fix width
                    .frame(height: 40)
                    .background(
                        RoundedRectangle(cornerRadius: 8)
                            .fill(Color(hex: "#F2F3F8"))
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 8)
                            .stroke(Color(hex: "#D0D5DD"), lineWidth: 1)
                    )
                }
            }

            // =========================
            // NAV ROW
            // =========================
            ZStack {

                Text(passengerVM.bookingconfirmTitle)
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundColor(Color(hex: "#1E293B"))

                HStack {

                    // ✅ giữ logic cũ
                    if passengerVM.bookingconfirmTitle == "Booking details" {
                        Button(action: handleBack) {
                            Image("chevron_left_flight")
                                .resizable()
                                .frame(width: 20, height: 20)
                                .padding(10)
                                .background(
                                    RoundedRectangle(cornerRadius: 12)
                                        .fill(Color(hex: "#F2F3F8"))
                                )
                        }
                    } else {
                        Color.clear.frame(width: 40, height: 40)
                    }

                    Spacer()
                }
            }
        }
        .padding(.top, 12)
        .padding(.horizontal, 16)
       // .padding(.top, safeTopInset() ) // ✅ dùng helper
        .padding(.bottom, 12)
        .background(Color.white)
       // .ignoresSafeArea(edges: .top)
        
    }
    
    private func safeTopInset() -> CGFloat {
        UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .first?.windows.first?.safeAreaInsets.top ?? 0
    }

    // MARK: - BACK BUTTON
    private var backToMyBookingButton: some View {
        Button {
            print("TAP TAP BACK FLIGHT !!!!")
            bookingRouter.path.removeAll()
            NotificationCenter.default.post(name: .goToMyBookingsTab, object: nil)
            appRouter.state = .home
            appRouter.activeTab = .bookings
            
        } label: {
            HStack(spacing: 8) {
                Spacer()
                Image("nav_BI")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 16, height: 16)
                Text("Back to my booking list.")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(Color(hex: "#3A6BB2"))
                Spacer()
            }
            .padding(.horizontal, 12)
            .frame(height: 48)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color.white)
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(Color(hex: "#3A6BB2"), lineWidth: 1)
                    )
            )
            .contentShape(Rectangle()) // ⭐ FIX
        }
    }
}










