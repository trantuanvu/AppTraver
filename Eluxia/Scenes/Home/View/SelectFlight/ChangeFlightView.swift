

import SwiftUI
import SwiftData

struct ChangeFlightView: View {
    @EnvironmentObject var vm: SelectFlightViewModel
    @EnvironmentObject var homeVM: HomeViewModel
    @Environment(\.modelContext) private var ctx
    @EnvironmentObject var bookingRouter: BookingRouter

   // @State private var activeTopTab: TabTop = .oneWay
    private var activeTopTab: Binding<TabTop> {
        Binding(
            get: {
                switch homeVM.tripType {
                case .oneWay:
                    return .oneWay
                case .roundTrip:
                    return .roundTrip
//                case .multiCity:
//                    return .multiCity
                }
            },
            set: { newValue in
                switch newValue {
                case .oneWay:
                    homeVM.tripType = .oneWay
                case .roundTrip:
                    homeVM.tripType = .roundTrip

                case .multiCity:
                    homeVM.tripType = .roundTrip
                }
            }
        )
    }
    
    @State private var showTravelerSheet: Bool = false
    @EnvironmentObject var passengerVM: PassengerInfoViewModel
    
    // 🔧 Thêm state mới
    @State private var showPassengerSheet: Bool = false
    @State private var showCabinClassSheet: Bool = false
    
    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .top) {

                // Dim 30% dưới
                Color.black.opacity(0.7)
                    .ignoresSafeArea()
                    .onTapGesture { withAnimation {
                        vm.activeSheet = .none
                        
                    } }

                // Sheet 70%
                ZStack(alignment: .top) {
                    Image("banner_change_flight")
                        .resizable()
                        .scaledToFill()
                        .frame(width: geo.size.width, height: geo.size.height * 0.7)
                        .clipped()
                        .cornerRadius(28, corners: [.bottomLeft, .bottomRight])

  
                    VStack {
                        Spacer()   // 👈 đẩy card xuống đáy banner
                        
                                            HStack {
                                                Button { withAnimation {
                                                    vm.activeSheet = .none
                                                } } label: {
                                                        Image("cancel_flight")
                                                            .resizable()
                                                            .frame(width: 20, height: 20)
                                                            .padding(10)
                                                            .background(Color.white.opacity(0.9))
                                                            .cornerRadius(8)
                                                    }
                                                    .frame(width: 44, height: 44)
                        
                                                    Spacer()
                                                    Text("Change Flight")
                                                        .font(.system(size: 22, weight: .semibold))
                                                        .foregroundColor(.black)
                                                    Spacer()
                                                    Color.clear.frame(width: 44, height: 70)
                                                }
                                                .padding(.top, geo.safeAreaInsets.top + 40)
                                                .padding(.horizontal, 16)
                        

                        VStack(spacing: 0) {

                            TopTabBar(activeTab: activeTopTab, tabs: visibleTopTabs)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 6)

                            switch activeTopTab.wrappedValue {
                            case .oneWay:
                                OneWayView(
                                    showTravelerSheet: $showTravelerSheet,
                                    showPassengerSheet: $showPassengerSheet,
                                    showCabinClassSheet: $showCabinClassSheet,
                                    onSearch: {
                                        await searchAndCloseSheet()
                                    }
                                )
                                .environmentObject(homeVM)
                                .environmentObject(vm)

                            case .roundTrip:
                                RoundTripView(
                                    showTravelerSheet: $showTravelerSheet,
                                    showPassengerSheet: $showPassengerSheet,
                                    showCabinClassSheet: $showCabinClassSheet,
                                    onSearch: {
                                        await searchAndCloseSheet()
                                    }
                                )
                                .environmentObject(homeVM)
                                .environmentObject(vm)

                            case .multiCity:
                                EmptyView()
                            }
                        }
                        .padding(16)
                        .background(
                            RoundedRectangle(cornerRadius: 20)
                                .fill(Color.white)
                                .shadow(color: .black.opacity(0.08), radius: 10, x: 0, y: 6)
                        )
                        .padding(.horizontal, 16)
                        .padding(.bottom, 24)
                    }
                    
                    .padding(.horizontal, 16)
                }
                .frame(height: geo.size.height * 0.7)
                .transition(.move(edge: .top).combined(with: .opacity))

                if showTravelerSheet {
                    TravelerView(isPresented: $showTravelerSheet)
                        .environmentObject(vm)
                        .zIndex(9999)
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                }
                
                
            }
        }


        .edgesIgnoringSafeArea(.all)
        .overlay(
            Group {
                if showPassengerSheet {
                    PassengerSheetView(isPresented: $showPassengerSheet)
                        .environmentObject(homeVM)
                        .environmentObject(passengerVM)
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                        .zIndex(9999)
                }

                if showCabinClassSheet {
                    CabinClassSheetView(isPresented: $showCabinClassSheet)
                        .environmentObject(homeVM)
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                        .zIndex(9999)
                }
            }
        )
        .animation(.easeInOut, value: showPassengerSheet)
        .animation(.easeInOut, value: showCabinClassSheet)
    }


    @State private var isMultiCityEnabled = false

    private var visibleTopTabs: [TabTop] {
        isMultiCityEnabled
            ? TabTop.allCases
            : TabTop.allCases.filter { $0 != .multiCity }
    }
    
 
    @MainActor
    private func searchAndCloseSheet() {

        Task {

            await MainActor.run {

                passengerVM.resetForNewTrip()

                vm.state = .loading

                vm.departFlights = []
                vm.departCheapest = []

                vm.selectedReturnFlight = nil
                vm.returnFlights = []
                vm.returnCheapest = []

                vm.activeMode = .depart

                withAnimation {
                    vm.activeSheet = .none
                }
            }

            // =========================
            // CASE: mở từ Return screen
            // =========================
            if vm.openedFromReturnScreen {

                await MainActor.run {

                    // trigger SelectFlightView reload
                    homeVM.shouldReloadDepartOnAppear = true

                    if !bookingRouter.path.isEmpty {
                        bookingRouter.path.removeLast()
                    }
                }

                return
            }

            // =========================
            // CASE: mở từ SelectFlightView
            // =========================

            await homeVM.searchFlights(ctx: ctx)

            try? await Task.sleep(nanoseconds: 400_000_000)

            guard let sid = homeVM.currentSessionId,
                  !sid.isEmpty else {

                await MainActor.run {
                    vm.state = .error("Missing session.")
                }
                return
            }

            await vm.loadFromLocal(
                ctx: ctx,
                sessionId: sid,
                mode: .depart,
                shouldResetFilters: true
            )

            await MainActor.run {
                vm.setActiveMode(.depart) // ✅ FIX QUAN TRỌNG

                homeVM.lastSearchHasResults = !vm.departFlights.isEmpty

                vm.state = vm.departFlights.isEmpty
                    ? .empty
                    : .results
            }
        }
    }
    
}


