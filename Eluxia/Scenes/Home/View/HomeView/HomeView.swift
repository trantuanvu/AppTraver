

import SwiftUI

struct HomeView: View {
    
    private var topTabBarWidth: CGFloat {
        switch visibleTopTabs.count {
        case 2: return 208   // gọn cho 2 tab
        case 3: return 320   // hoặc 340 tuỳ chữ
        default: return 208
        }
    }
    
    private var headerHeight: CGFloat {
        // phải khớp với HeaderLogoView: safeTop + 64
        let safeTop = UIApplication.shared.connectedScenes
            .compactMap { ($0 as? UIWindowScene)?.keyWindow }
            .first?.safeAreaInsets.top ?? 0
        return safeTop + 64
    }
    
    @State private var showPassengerSheet: Bool = false
    @State private var showCabinClassSheet: Bool = false
    
    @EnvironmentObject var appRouter: AppRouter
    @State private var activeTab: Tab = .home
    @Namespace private var animation
    @State private var tabShapePosition: CGPoint = .zero
    
    @State private var activeTopTab: TabTop = .oneWay
    @State private var isMultiCityEnabled = false   // 👈 bật/tắt Multi-city

    private var visibleTopTabs: [TabTop] {
        isMultiCityEnabled ? TabTop.allCases : TabTop.allCases.filter { $0 != .multiCity }
    }
    private let bannerHeight: CGFloat = 240
    
    // Scroll tracking
    @State private var lastOffset: CGFloat = 0
    @State private var isHeaderVisible: Bool = true
    @State private var showTravelerSheet: Bool = false
    @EnvironmentObject var homeVM: HomeViewModel
    @State private var showLanguageCurrencySheet: Bool = false
    
    @State private var selectedLanguageCode = "en"
    @State private var selectedLanguage = "EN"
    @State private var selectedCurrency = "USD"

    @EnvironmentObject var sfVM: SelectFlightViewModel
    @EnvironmentObject var airportVM: AirportSearchViewModel
    @EnvironmentObject var bookingRouter: BookingRouter
    @EnvironmentObject var accountRouter: AccountRouter
    
    @EnvironmentObject var passengerVM: PassengerInfoViewModel
    @EnvironmentObject var bookingConfirmation: BookingConfirmationViewModel
    @EnvironmentObject var authVM: AuthChallengeViewModel
    @EnvironmentObject var accountVM: MyAccountViewModel
    @EnvironmentObject var toastManager: ToastManager

  
    
    // [ADDED] Size tính toán cho TopTabBar
    private let tabBarChipHeight: CGFloat = 44      // chiều cao “chip” trong TopTabBar
    private let tabBarInnerVPad: CGFloat = 10       // bạn đang dùng .padding(.vertical, 10)
    private var tabBarVisualHeight: CGFloat { tabBarChipHeight + tabBarInnerVPad * 2 } // ≈ 64
    private let liftTopBlock: CGFloat = 60
    
    init() {
        UITabBar.appearance().isHidden = true
        
        let appearance = UINavigationBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = .clear
        appearance.shadowColor = .clear
        
        UINavigationBar.appearance().standardAppearance = appearance
        UINavigationBar.appearance().scrollEdgeAppearance = appearance
        UINavigationBar.appearance().compactAppearance = appearance
    }

    //$bookingRouter.path
    var body: some View {
        NavigationStack(path: $bookingRouter.path) {
            VStack(spacing: 0) {
                //$activeTab
                TabView(selection: $appRouter.activeTab) {
                    homeTabContent
            
                        .tag(AppTab.home)
                  
                    MyBookingsView()
                       
                        .tag(AppTab.bookings)
                    
                    MyDiscountView()
                     
                        .tag(AppTab.myBookings)
                 
                    MyAccountView()
                    
                        .tag(AppTab.account)
                 
                }
                CustomTabBar()
                   
            }
            // 🔥 CHẶN KEYBOARD NGAY TẠI STACK NÀY
            .ignoresSafeArea(.keyboard, edges: .bottom)
            
            .sheet(isPresented: $showLanguageCurrencySheet) {
                LanguageCurrencyBottomSheetView(
                    isPresented: $showLanguageCurrencySheet,
                    selectedLanguage: $selectedLanguage,
                    selectedCurrency: $selectedCurrency,
                    selectedLanguageCode: $selectedLanguageCode
                )
            }
            .animation(.easeInOut, value: isHeaderVisible)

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
            
            .environmentObject(homeVM)
            .environmentObject(bookingRouter)
            .environmentObject(sfVM)
            .environmentObject(airportVM)
            .navigationDestination(for: BookingRoute.self) { route in
                switch route {
               case .selectFlight(let vm):

                    SelectFlightView(vm: vm).environmentObject(bookingRouter)
                case .yourFlight(let flights):   // 👈 match kèm flight
                    YourFlightView(flight: flights)
                          .environmentObject(bookingRouter)
                          .environmentObject(homeVM)
                          .environmentObject(sfVM)
                case .passengerInfo:
                   
                    PassengerInformationView()
                        .environmentObject(homeVM)
                        .environmentObject(sfVM)
                        .environmentObject(bookingRouter)
                        .environmentObject(bookingConfirmation)
                        .environmentObject(passengerVM)
              
                case .returnFlight(outbound: let outbound):
                    ReturnFlightView(outboundFlight: outbound)
                        .environmentObject(bookingRouter)
                        .environmentObject(homeVM)
                 
                case .yourFlightDepart(let outbound):
                        YourFlightViewDepartView(flight: outbound)
                            .environmentObject(bookingRouter)
                            .environmentObject(homeVM)

                case .yourFlightReturn(let inbound):
                        YourFlightViewReturnView(flight: inbound)
                            .environmentObject(bookingRouter)
                            .environmentObject(homeVM)

                case .payment:
                    PaymentView()
                        .environmentObject(bookingRouter)
                        .environmentObject(passengerVM)      // nếu passengerVM được tạo ở cấp trên
                        .environmentObject(bookingConfirmation)
                case .bookingConfirmation:
                    BookingConfirmationView()
                        .environmentObject(bookingRouter)
                        .environmentObject(passengerVM)
                        .environmentObject(bookingConfirmation)
                    
                case .myProfile:

                    MyProfileView(
                        viewModel: accountVM
                    )

                case .deleteAccount:

                    DeleteAccountView()
                    
              
                case .verifyDeleteAccount:

                    VerifyDeleteView()
                    
                case .accountDeleted:

                    AccountDeletedView {

                        // action về Home
                        bookingRouter.path.removeAll()

                        appRouter.activeTab = .home
                    }
                    
                }
            }
            
            

        }
       
        .validationOverlay(homeVM)
        .toast(manager: toastManager, position: .top)
        .onReceive(NotificationCenter.default.publisher(for: .goToMyBookingsTab)) { _ in
    
            appRouter.activeTab = .bookings
        }
        .onReceive(NotificationCenter.default.publisher(for: .goToHomeTab)) { _ in
 
            appRouter.activeTab = .home
        }
        

    }
    
    @ViewBuilder
    private var homeTabContent: some View {
        ZStack(alignment: .top) {
            // BG giữ nguyên
            LinearGradient(
                gradient: Gradient(colors: [
                    Color(hex: "#FFFFFF"),
                    Color(hex: "#9CB6E4"),
                    Color(hex: "#6FAED9"),
                    Color(hex: "#EBEDF4"),
                    Color(hex: "#3BA6E8")
                ]),
                startPoint: .bottom,
                endPoint: .top
            )
            .ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(spacing: 0) {
                    // 1) Banner trên cùng
                    bannerView

                    VStack(spacing: 16) {

                        // Card chứa cả TopTabBar + Content
                        VStack(spacing: 0) {

                            TopTabBar(activeTab: $activeTopTab, tabs: visibleTopTabs)
                                .padding(.horizontal, 8) // nhỏ gọn vừa đủ
                                .padding(.vertical, 6)
                                

                            activeTopTabView
                                .padding(.top, -15)
                              
                        }
                        .padding(16)
                        .background(
                            RoundedRectangle(cornerRadius: 20)
                                .fill(Color.white)
                                .shadow(color: .black.opacity(0.08), radius: 10, x: 0, y: 6)
                        )
                        .padding(.horizontal, 16)
                        
                    }
                    .padding(.top, -80) // đè nhẹ vào banner
                    
                    
                }
            }
            .coordinateSpace(name: "SCROLL")
            .ignoresSafeArea(edges: .top)
            
            // Header cũ (logo/flag/Sign in)
            headerLayer
                .zIndex(3)
                
        }
    }

    // MARK: - Banner
    @ViewBuilder
    private var bannerView: some View {
        GeometryReader { geo in
            let minY = geo.frame(in: .named("SCROLL")).minY
            Image("homepage_banner")
                .resizable()
                .scaledToFill()
                .frame(width: geo.size.width, height: (minY > 0 ? bannerHeight + minY : bannerHeight))
                .clipShape(RoundedCorner(radius: 24, corners: [.bottomLeft, .bottomRight]))
                .offset(y: (minY > 0) ? -minY : 0)
                .frame(height: bannerHeight)
                .onChange(of: minY) { _, newValue in handleScroll(newValue) }
                .ignoresSafeArea(edges: .top)
        }
        .frame(height: bannerHeight)
    }
    
    // MARK: - Active Top Tab Views
    @ViewBuilder
    private var activeTopTabView: some View {
        switch activeTopTab {
        case .oneWay:
            OneWayView(
                showTravelerSheet: $showTravelerSheet,
                showPassengerSheet: $showPassengerSheet,
                showCabinClassSheet: $showCabinClassSheet,
                onSearch: {
                    await MainActor.run {
                  
                    
                           bookingRouter.path = [.selectFlight(vm: sfVM)]
                        
                      
                        
                    }
                }
            )
          
              //  .padding(.top, -55)
                .environmentObject(homeVM)
                .environmentObject(bookingRouter)
                .environmentObject(sfVM)
        case .roundTrip:
            RoundTripView(
                       showTravelerSheet: $showTravelerSheet,
                       showPassengerSheet: $showPassengerSheet,
                       showCabinClassSheet: $showCabinClassSheet,
                       onSearch: {
                           await MainActor.run {
                              bookingRouter.path.append(.selectFlight(vm: sfVM))
                              
                           }
                       }
                   )
           
               
                .environmentObject(homeVM)
                .environmentObject(bookingRouter)
                .environmentObject(sfVM)
        case .multiCity:
            MultiCityView(homeVM: homeVM, showTravelerSheet: $showTravelerSheet)
       
                .environmentObject(bookingRouter)
        }
    }
    
    // MARK: - Header Layer
    @ViewBuilder
    private var headerLayer: some View {
        if isHeaderVisible {
            VStack(spacing: 20) {
                HeaderView(
                    showLanguageCurrencySheet: $showLanguageCurrencySheet,
                    selectedLanguage: $selectedLanguage,
                    selectedCurrency: $selectedCurrency,
                    selectedLanguageCode: $selectedLanguageCode,
                    onSignInTapped: { appRouter.state = .login(source: .home) }
                )
                .padding(.horizontal, 16)
                .padding(.top, -40)
                
            }
            .transition(.move(edge: .top).combined(with: .opacity))
            .zIndex(1)
        } else {
            HeaderLogoView()
                .ignoresSafeArea(edges: .top)
                .transition(.move(edge: .top).combined(with: .opacity))
                .ignoresSafeArea(edges: .top)
                .zIndex(1)
        }
    }
    
    // MARK: - Sticky TopTabBar (giữ nguyên UI hiện tại)
    @ViewBuilder
    private var stickyTopTabBar: some View {
        TopTabBar(activeTab: $activeTopTab, tabs: visibleTopTabs)
            // giữ y nguyên padding & layout như bạn đang dùng
            .padding(.horizontal, 12)
            .padding(.vertical, 10)
            .frame(width: topTabBarWidth)              // width co giãn theo số tab

            .padding(.top, 30)
            .animation(.spring(response: 0.35, dampingFraction: 0.8), value: visibleTopTabs.count)
            // logic ẩn MultiCity không đổi
            .onChange(of: isMultiCityEnabled) { _, enabled in
                if !enabled && activeTopTab == .multiCity {
                    activeTopTab = .oneWay
                }
            }
        // check login
            
    }

    // MARK: - Scroll Handling
    private func handleScroll(_ offset: CGFloat) {
        let delta = offset - lastOffset
        let threshold: CGFloat = 8
        if offset > -10 { withAnimation(.easeOut) { isHeaderVisible = true } }
        else if delta < -threshold { withAnimation(.easeInOut) { isHeaderVisible = false } }
        else if delta > threshold { withAnimation(.easeInOut) { isHeaderVisible = true } }
        lastOffset = offset
    }
    //rawValue
    //$activeTab
    // MARK: - Custom Tab Bar

    @ViewBuilder
    func CustomTabBar(
        _ tint: Color = Color(hex: "#4FAFE8"),
        _ inactiveTint: Color = Color(hex: "#B4A4CB").opacity(0.6)
    ) -> some View {
        
        HStack(spacing: 0) {
            ForEach(AppTab.allCases, id: \.self) { tab in
                TabItem(
                    tint: tint,
                    inactiveTint: inactiveTint,
                    tab: tab,
                    animation: animation,
                    activeTab: $appRouter.activeTab,
                    position: $tabShapePosition
                )
                .frame(maxWidth: .infinity)
            }
        }
        .padding(.horizontal, 12)
        .padding(.top, 8)
        .padding(.bottom, 12)
        
        // ✅ FIX: nền đồng bộ
        .background(
            Color.white
                .overlay(
                    Rectangle()
                        .fill(Color(hex: "#F3F4F6"))
                        .frame(height: 1.5),
                    alignment: .top
                )
                .ignoresSafeArea(edges: .bottom)
        )
        
       
    }
    
    @MainActor
    private func ensureDeviceReady() async {
        if let _ = await DeviceSessionManager.shared.getSessionId(),
           let _ = await TokenManager.shared.getAccessToken() {
            return
        }

        await authVM.runDeviceAuthFlowSession()
       
    }

    private func topSafeArea() -> CGFloat {
        UIApplication.shared.connectedScenes
            .compactMap { ($0 as? UIWindowScene)?.keyWindow }
            .first?.safeAreaInsets.top ?? 0
    }
}

#Preview {
    HomeView()
}


