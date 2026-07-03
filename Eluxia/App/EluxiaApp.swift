


import SwiftUI
import Firebase
import GoogleSignIn
import SwiftData
import SDWebImageSVGCoder
import SDWebImage
import SDWebImageSwiftUI

@main
struct EluxiaApp: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) var appDelegate
    
    @StateObject private var appRouter = AppRouter()
    @AppStorage("hasSeenOnboarding") var hasSeenOnboarding: Bool = false
    @StateObject private var toastManager = ToastManager()
    @StateObject private var signInViewModel = SignInViewModel()
    @StateObject private var bookingRouter = BookingRouter()
    @StateObject var homeViewModel = HomeViewModel()
    @StateObject var selectVM = SelectFlightViewModel()
    @StateObject private var accountVM = MyAccountViewModel()
    @State private var showSplash = true
    @StateObject var airportVM = AirportSearchViewModel()
    @StateObject private var passengerVM = PassengerInfoViewModel()
    @StateObject private var bookingConfirmationVM = BookingConfirmationViewModel()
    @StateObject private var userSession = UserSession()
    @StateObject private var authVM = AuthChallengeViewModel()
    @StateObject private var networkMonitor = NetworkMonitor()
    @StateObject private var accountRouter = AccountRouter()
    @StateObject private var deleteAccountViewModel = DeleteAccountViewModel()
    @StateObject private var sessionManager = SessionManager.shared

   
    init() {
            // Cho SDWebImage biết cách decode SVG
          SDImageCodersManager.shared.addCoder(SDImageSVGCoder.shared)
          SDWebImageDownloader.shared.config.maxConcurrentDownloads = 3
          SDWebImageDownloader.shared.config.downloadTimeout = 10

          // Cache
          let cache = SDImageCache.shared
          cache.config.maxMemoryCost = 50 * 1024 * 1024
          cache.config.maxDiskSize   = 200 * 1024 * 1024
          cache.config.shouldUseWeakMemoryCache = true
        
        let uuid = DeviceUUIDManager.shared.uuid
        print("🚀 APP START – DEVICE UUID:", uuid)
        

        let appearance = UINavigationBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = .clear
        appearance.shadowColor = .clear
        appearance.backgroundEffect = nil

        UINavigationBar.appearance().standardAppearance = appearance
        UINavigationBar.appearance().scrollEdgeAppearance = appearance
        
        }
    
    // Single container
     private let container: ModelContainer = {
         // Dùng default configuration để mọi nơi giống nhau
         let schema = Schema([
             SDSearchSession.self, SDFlight.self,
             SDFilterInfo.self, SDFilterStop.self, SDFilterAirline.self,
             SDSortInfo.self
         ])
         return try! ModelContainer(for: schema)
     }()
    
    
    var body: some Scene {
        WindowGroup {
            ZStack {
                if showSplash {
                    SplashView {
                        // 1. Ẩn splash bằng animation
                        withAnimation(.easeInOut(duration: 0.5)) {
                            showSplash = false
                        }
                        
                        // 2. Sau khi animation kết thúc mới check token
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                            Task {
                                await checkToken()
                            }
                        }
                    }
                } else {
                    rootView
                }
                if !networkMonitor.isConnected {
                    NoInternetOverlayView {
                    }
                }
            }
            // 🔥🔥🔥 THÊM DÒNG NÀY 🔥🔥🔥
            .preferredColorScheme(.light)
            // ⬇️⬇️⬇️ ÁP TOÀN CÂY VIEW ⬇️⬇️⬇️
            .buttonStyle(PlainCapsuleButtonStyle())     // hoặc .buttonStyle(.plain)
            .tint(.clear)                                // ngăn iOS tự overlay tint/nền
            // “Vá” thanh điều hướng/đáy để tránh material xám:
            .toolbarBackground(.clear, for: .navigationBar, .bottomBar)
            .toolbarBackground(.hidden, for: .navigationBar, .bottomBar)
            
           // thêm
            .onReceive(sessionManager.$event.compactMap { $0 }) { event in

                switch event {

                case .sessionExpired,
                     .forceLogout,
                     .accountDeleted:

                    userSession.logout()

                    passengerVM.resetAll()

                    bookingRouter.path.removeAll()

                    appRouter.activeTab = .home

                default:
                    break
                }
            }
            // 
            
            .environmentObject(userSession)
            .onAppear {
                signInViewModel.userSession = userSession
            }
            .onOpenURL { url in
                           // Chỉ intercept schema kfly://
                           guard url.scheme == "kfly" else { return }
                           // Gửi thông báo hoặc trực tiếp handle
                           NotificationCenter.default.post(name: .didReceivePaymentCallback, object: url)
                print("🔔 didReceivePaymentCallback:", url.absoluteString)
                
                       }
            .environmentObject(accountRouter)
            .environmentObject(appRouter)
            .environmentObject(toastManager)
            .environmentObject(signInViewModel)
            .environmentObject(bookingRouter)
            .environmentObject(homeViewModel)
            .environmentObject(accountVM)
            .environmentObject(airportVM)
            .environmentObject(passengerVM)
            .environmentObject(bookingConfirmationVM)
            .modelContainer(container) // <-- inject 1 lần ở đây
            .environmentObject(selectVM)
            .environmentObject(authVM)
            .environmentObject(deleteAccountViewModel)
            .environmentObject(sessionManager)
            
        }
    }
    
    // MARK: - Root View logic
    @ViewBuilder
    var rootView: some View {
        switch appRouter.state {
        case .tutorial:
            if hasSeenOnboarding {
               // SignInView()
                HomeView()
                    .environmentObject(appRouter)
                    .environmentObject(bookingRouter)
            } else {
                OnboardingView()
            }
        case .login:
            SignInView()
        case .home:
            HomeView()
                .environmentObject(appRouter)
                .environmentObject(bookingRouter)
               
        case .splash:
            SplashView {} // fallback

            
        case .booking:
            NavigationStack(path: $bookingRouter.path) {

                SelectFlightView() // ✅ ROOT

                .navigationDestination(for: BookingRoute.self) { route in
                    switch route {

                    case .yourFlight(let flight):
                        YourFlightView(flight: flight)

                    case .passengerInfo:
                        PassengerInformationView()

                    case .payment:
                        PaymentView()

                    case .bookingConfirmation(let id):
                        BookingConfirmationView()

                    default:
                           // ❗ Không render EmptyView vô điều kiện nữa
                           // → tránh màn trắng nếu route bị mismatch
                           Color.clear
                               .onAppear {
                                   print("⚠️ Unknown route:", route)

                                   // Optional: fallback an toàn
                                   
                                    appRouter.state = .home
                               }
                    }
                }
            }
            // ✅ FIX QUAN TRỌNG
               .onChange(of: bookingRouter.path) { _, newValue in
                   print("📉 PATH CHANGED:", newValue.count)

                   if newValue.isEmpty {
                       print("🔥 POP TO ROOT → GO HOME")

                       DispatchQueue.main.async {
                           bookingRouter.path.removeAll()
                           appRouter.state = .home
                       }
                   }
               }
//            
            
        case .bookingconfirmation:
            BookingConfirmationView()
                .environmentObject(appRouter)
                .environmentObject(bookingRouter)
                .environmentObject(passengerVM)
                .environmentObject(bookingConfirmationVM)
              
        }
    }
    
    private func checkToken() async {
        // ⛔️ CHƯA ONBOARDING → KHÔNG CHECK TOKEN
        guard hasSeenOnboarding else {
            await MainActor.run {
                appRouter.state = .tutorial
            }
            return
        }

        let token = await TokenManager.shared.getAccessToken()

        await MainActor.run {
            if token != nil {
                appRouter.state = .home
                userSession.restoreSession()
            } else {
                appRouter.state = .tutorial
            }
        }
    }
}
