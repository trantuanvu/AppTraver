



import SwiftUI

struct BookingFlowContainer: View {
    @EnvironmentObject var bookingRouter: BookingRouter
    @EnvironmentObject var appRouter: AppRouter
    @EnvironmentObject var homeVM: HomeViewModel
    @EnvironmentObject var sfVM: SelectFlightViewModel
    @EnvironmentObject var accountVM: MyAccountViewModel 

    @Binding var activeTopTab: TabTop
    @Binding var showTravelerSheet: Bool
    
    @EnvironmentObject var passengerVM: PassengerInfoViewModel
    @EnvironmentObject var bookingConfirmation: BookingConfirmationViewModel
    @State private var showPassengerSheet: Bool = false
    @State private var showCabinClassSheet: Bool = false

    var body: some View {
        NavigationStack(path: $bookingRouter.path) {
            VStack(spacing: 16) {
                switch activeTopTab {
                case .oneWay:
                    OneWayView(
                        showTravelerSheet: $showTravelerSheet,
                        showPassengerSheet: $showPassengerSheet,   // ✅ added
                        showCabinClassSheet: $showCabinClassSheet,
                        // 🔧 ADDED: onSearch từ Home → chỉ push SelectFlightView.
                        onSearch: {
                            // Home flow: điều hướng, API sẽ chạy trong SelectFlightView.task
                            await MainActor.run {
                             
                                bookingRouter.path.append(.selectFlight(vm: sfVM))
                            
                            }
                        }
                    )
                    .environmentObject(homeVM)
                    .environmentObject(bookingRouter)
                    .environmentObject(sfVM)
                    .onAppear { resetRoundTripState() } // giữ nguyên

                case .roundTrip:
                    RoundTripView(
                        showTravelerSheet: $showTravelerSheet,
                        showPassengerSheet: $showPassengerSheet,
                        showCabinClassSheet: $showCabinClassSheet,
                        // 🔧 ADDED: onSearch từ Home → chỉ push SelectFlightView.
                        onSearch: {
                            await MainActor.run {
                           
                                bookingRouter.path.append(.selectFlight(vm: sfVM))
                               
                            }
                        }
                    )
                    .environmentObject(homeVM)
                    .environmentObject(bookingRouter)
                    .environmentObject(sfVM)
                    .onAppear { resetOneWayState() } // giữ nguyên

                case .multiCity:
                    MultiCityView(homeVM: homeVM, showTravelerSheet: $showTravelerSheet)
                        .environmentObject(homeVM)
                        .environmentObject(bookingRouter)
                }
            }
            .navigationDestination(for: BookingRoute.self) { route in
                switch route {
                    //test

                case .selectFlight:
                    SelectFlightView(vm: sfVM)
                        .environmentObject(bookingRouter)
                        .environmentObject(homeVM)
                        .environmentObject(sfVM)

                case .yourFlight(let flight):
                    YourFlightView(flight: flight)
                        .environmentObject(bookingRouter)
                        .environmentObject(homeVM)
                        .environmentObject(sfVM)
                        .environmentObject(bookingConfirmation)
                        .environmentObject(passengerVM)

                case .passengerInfo:
                    PassengerInformationView()
                        .environmentObject(homeVM)
                        .environmentObject(sfVM)
                        .environmentObject(bookingRouter)
                        .environmentObject(passengerVM)
                        .environmentObject(bookingConfirmation)
                case .returnFlight(outbound: let outbound):
                    ReturnFlightView(outboundFlight: outbound)
                        .environmentObject(bookingRouter)
                        .environmentObject(homeVM)
                        .environmentObject(sfVM)
                
                    // BookingFlowContainer.swift (bổ sung 2 route mới trong switch)
                case .yourFlightDepart(let outbound):
                        YourFlightViewDepartView(flight: outbound)
                            .environmentObject(bookingRouter)
                            .environmentObject(homeVM)
                            .environmentObject(sfVM)

                case .yourFlightReturn(let inbound):
                        YourFlightViewReturnView(flight: inbound)
                            .environmentObject(bookingRouter)
                            .environmentObject(homeVM)
                            .environmentObject(sfVM)

                case .payment:
                    PaymentView()
                        .environmentObject(bookingRouter)
                        .environmentObject(passengerVM)
                        .environmentObject(sfVM)
                        .environmentObject(bookingConfirmation)
                case .bookingConfirmation:
                    BookingConfirmationView()
                        .environmentObject(bookingRouter)
                        .environmentObject(passengerVM)
                        .environmentObject(sfVM)
                        .environmentObject(bookingConfirmation)
                    
                case .myProfile:
                    MyProfileView(
                        viewModel: accountVM
                    )
                    .environmentObject(bookingRouter)
                    .environmentObject(passengerVM)

                case .deleteAccount:
                    DeleteAccountView()
                        .environmentObject(bookingRouter)
                    
                case .verifyDeleteAccount:
                    VerifyDeleteView()
                        .environmentObject(bookingRouter)
                      
                 
                case .accountDeleted:

                    AccountDeletedView {

                        // action về Home
                        bookingRouter.path.removeAll()

                        appRouter.activeTab = .home
                    }
                    
                }
            }
        }
    }

    // MARK: - Reset state helpers
    private func resetRoundTripState() {
        sfVM.selectedSummaryFlight = nil
        sfVM.selectedReturnFlight = nil
        sfVM.selectedDetailFlight = nil
        sfVM.selectedDepartFlight = nil
        sfVM.selectedReturnFlight = nil
        sfVM.isDepartFlight = true
    }

    private func resetOneWayState() {
        sfVM.selectedSummaryFlight = nil
        sfVM.selectedReturnFlight = nil
        sfVM.selectedDetailFlight = nil
        sfVM.isDepartFlight = true
    }
}
