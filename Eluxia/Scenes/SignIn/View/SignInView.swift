////

import SwiftUI
import Firebase
import GoogleSignIn
import FirebaseAuth
import AuthenticationServices

enum Layout {
    static let horizontal: CGFloat = 35
}

struct SignInView: View {

    @EnvironmentObject var viewModel: SignInViewModel
    @EnvironmentObject var passengerVM: PassengerInfoViewModel
    @EnvironmentObject var toastManager: ToastManager
    @Environment(\.openURL) var openURL
    @EnvironmentObject var bookingRouter: BookingRouter
    
    
    @State private var path: [RouterFlowSignIn] = []
    @EnvironmentObject var appRouter: AppRouter
    @State private var isLoading: Bool = false
    @AppStorage("log_Status") var log_Status = false
    @FocusState private var isEmailFocused: Bool
    @StateObject private var appleLoginManager = AppleLoginManager()


    var body: some View {

        NavigationStack(path: $path) {
            
                VStack(spacing: 0) {
                    
                    ZStack(alignment: .topLeading) {

                                 // MARK: - Banner
                                 Image("flightbanner")
                                     .resizable()
                                     .scaledToFill()
                                     .frame(height: 258)
                                     .frame(maxWidth: .infinity)
                                     .clipped()
                                     .ignoresSafeArea(.all, edges: .top)

                                 // MARK: - BACK BUTTON (OVERLAY)
                                 Button {
                                     handleBack()
                                 } label: {
                                     Image("back")
                                         .resizable()
                                         .scaledToFit()
                                         .frame(width: 28, height: 28)
                                         .padding(12)
                                 }
                                 .padding(.top,  -10)
                                 .padding(.leading, 16)
                                 .zIndex(10)

                                 // MARK: - dismiss tap
                                 Color.clear
                                     .contentShape(Rectangle())
                                     .onTapGesture {
                                         isEmailFocused = false
                                     }
                             }
                             .frame(height: 258)
                 
                    // MARK: - Content
                    VStack() {
        
                        // MARK: - Form
                        VStack(alignment: .leading, spacing: 16) {
                            
                            Text("Email")
                                .foregroundColor(Color(hex: "#0F1330"))
                                .font(.system(size: 14, weight: .medium))
                                .padding(.top, 50)
                            
                            LoginTextField(
                                icon: "",
                                placeholder: "example@email.com",
                                text: $viewModel.email,
                                emailError: $viewModel.emailError
                            )
                            .focused($isEmailFocused)
                            
                            // Continue
                            Button {
                                viewModel.currentTitle = "Sign in with OTP"
                                viewModel.currentScreen = .signIn
                                handleContinue()
                            } label: {
                                ZStack {
                                if viewModel.isLoading {
                                    HStack(spacing: 8) {
                                        CustomSpinner(size: 18, lineWidth: 2.5, color: .white)
                                        Text("Please wait")
                                            .fontWeight(.semibold)
                                    }
                                } else {
                                    Text("Continue")
                                        .font(.system(size: 16, weight: .semibold))
                                }
                            }
                            .frame(height: 50)
                            .frame(maxWidth: .infinity)
                            .contentShape(Rectangle())
                            
                        }
                            .background(
                                viewModel.isLoading
                                ? Color(hex: "#A1A1AA")
                                : Color(hex: "#3A6BB2")
                            )
                            .foregroundColor(.white)
                            .cornerRadius(12)
                            .buttonStyle(.plain)
                            
                            // 🔥 OR DIVIDER – GIẢM KHOẢNG CÁCH
                            OrDivider()
                                .padding(.top, 8)
                                .padding(.bottom, 10)
                            
                            // -------- Apple --------
                        
                            Button {

                                handleAppleLogin()

                            } label: {

                                HStack(spacing: 10) {

                                    Image(systemName: "apple.logo")
                                        .font(.system(size: 22))

                                    Text("Continue with Apple")
                                        .font(.system(size: 16, weight: .semibold))
                                }
                                .foregroundColor(Color(hex: "#3A6BB2"))
                                .frame(maxWidth: .infinity)
                                .frame(height: 50)
                                .contentShape(Rectangle())
                            }
                            .background(Color.white)
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(
                                        Color(hex: "#3A6BB2"),
                                        lineWidth: 1
                                    )
                            )
                            .cornerRadius(12)
                            .buttonStyle(.plain)
                            
                            
                            // -------- Google --------
                        
                            Button {
                                handelGoogleSignIn()
                            } label: {
                                HStack(spacing: 10) {
                                    Image("google_logo")
                                        .resizable()
                                        .frame(width: 35, height: 35)
                                    
                                    Text("Continue with Google")
                                        .font(.system(size: 16, weight: .semibold))
                                }
                                .foregroundColor(Color(hex: "#3A6BB2"))
                                .frame(maxWidth: .infinity)
                                .frame(height: 50)
                                .contentShape(Rectangle())
                            }
                           
                            .background(Color.white)
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(Color(hex: "#3A6BB2"), lineWidth: 1)
                            )
                            .cornerRadius(12)
                            .buttonStyle(.plain)
                           
                            // Password
                            Button {
                                path.append(.signInwithPassword)
                               // viewModel.currentTitle = "Sign in with password"
                            } label: {
                                Text("Continue with password")
                                    .foregroundColor(Color(hex: "#3A6BB2"))
                                    .font(.system(size: 16, weight: .semibold))
                                    .frame(maxWidth: .infinity)
                                    .frame(height: 50)
                                    .contentShape(Rectangle())
                            }
                            .background(Color.white)
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(Color(hex: "#3A6BB2"), lineWidth: 1)
                            )
                            .cornerRadius(12)
                            .buttonStyle(.plain)
                            // Terms
                            TermsView()
                                .padding(.top, 8)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)

                        Spacer()
                        
                    }
                    //.frame(maxWidth: .infinity)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, Layout.horizontal)
                    .padding(.bottom, 24)
                   
                }
                //.padding(.horizontal, Layout.horizontal)
                .navigationBarBackButtonHidden(true)
                .onChange(of: path) { _, newValue in
                if newValue.isEmpty {
                    // Đã back về root SignInView
                    viewModel.email = ""
                    viewModel.emailError = nil
                    isEmailFocused = false
                }
            }
            
            .onChange(of: log_Status) { _, isLoggedIn in
                if !isLoggedIn {
                    // 🔥 user đã logout hoặc quay lại SignIn
                    viewModel.email = ""
                    viewModel.emailError = nil
                    isEmailFocused = false
                }
            }
            .onAppear {

                appleLoginManager.onLoginSuccess = { payload in

                    Task {

                        await MainActor.run {
                            viewModel.applePayload = payload
                        }

                        await viewModel.loginWithApple()
                    }
                }

                // ✅ ADD THIS
                appleLoginManager.onLoginError = { message in

                    toastManager.show(
                        type: .error,
                        title: "Apple Sign In Failed",
                        message: message,
                        isError: true
                    )
                }
            }

            .onAppear {
                if !log_Status {
                    viewModel.email = ""
                    viewModel.emailError = nil
                    isEmailFocused = false
                }
            }
            
            .overlay {
                if viewModel.isGoogleProcessing {
                    FullscreenLoadingView(
                        message: "Signing in with Google...",
                        subtitle: "Please wait a moment"
                    )
                    .ignoresSafeArea()
                    .zIndex(9999)
                }
                if viewModel.isAppleProcessing {

                       FullscreenLoadingView(
                           message: "Signing in with Apple...",
                           subtitle: "Please wait a moment"
                       )
                       .ignoresSafeArea()
                       .zIndex(9999)
                   }
            }
            //.allowsHitTesting(!viewModel.isGoogleProcessing)
            .allowsHitTesting(
                !viewModel.isGoogleProcessing &&
                !viewModel.isAppleProcessing
            )

            // MARK: - State
            .onChange(of: viewModel.state) { _, newState in
                switch newState {

                case .success:
                    switch viewModel.currentAction {

                    case .sendOtp:
                        // ✅ OTP gửi thành công → sang màn OTP
                        path.append(.signInwithOTP)
                    case .signInPassword:
                          path.append(.congratulation)

                    case .signIn:
                        // ✅ Login thành công → vào app
                        Task {
                                    await passengerVM.fetchContactHistory()
                                    await passengerVM.fetchUserProfile()
                            
                                }
                          log_Status = true
                          // ✅ ADD 3 DÒNG NÀY
                          viewModel.email = ""
                          viewModel.emailError = nil
                          isEmailFocused = false
                        
                        if case .login(let source) = appRouter.state {
                            switch source {
                            case .home:
                                appRouter.state = .home
                            case .account:
                                appRouter.state = .home
                                appRouter.activeTab = .account
                            case .passengerInfo:

                                DispatchQueue.main.async {
                                       appRouter.state = .booking   // ✅ QUAN TRỌNG NHẤT
                                   }
                                
                                DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                                    bookingRouter.path = passengerVM.pathBeforeLogin
                                    passengerVM.pathBeforeLogin = []
                                }
                                
                            case .myBookings:
                                appRouter.state = .home          // ✅ FIX
                                appRouter.activeTab = .bookings
                            case .bookingConfirmation:
                                appRouter.state = .bookingconfirmation
                                    
                            }
                        }

                    default:
                        break
                    }

                    viewModel.state = .idle

                case .error(let message):
                    toastManager.show(
                        type: .error,
                        title: "Error!",
                        message: message,
                        isError: true
                    )
                    viewModel.state = .idle

                default:
                    break
                }
            }

            // MARK: - Navigation
            .navigationDestination(for: RouterFlowSignIn.self) { router in
                switch router {
                case .signInwithPassword:
                    SignInPasswordView(path: $path)
                case .signInwithOTP:
                    OTPView(path: $path)
                case .congratulation:
             
                    CongratulationsView(path: $path)
                        .toolbar(.hidden, for: .navigationBar)
                case .forgotPassword:
                    ForgotPasswordView(path: $path)
                case .setNewPassword:
                    SetnewPasswordView(path: $path)
                }
            }
        }
       
        .toast(manager: toastManager, position: .top)
        .toolbar(.hidden, for: .navigationBar)
        .navigationBarHidden(true)
        
    }
    
    private func handleAppleLogin() {

        print("🍎 BUTTON APPLE TAPPED")

        appleLoginManager.startLogin()
    }
    
    
    private func handleBack() {
        if !path.isEmpty {
            path.removeLast()
        } else {
            switch appRouter.state {

            case .login(let source):
                switch source {
                case .home:
                    appRouter.state = .home

                case .account:
                    appRouter.state = .home
                    appRouter.activeTab = .account

                case .passengerInfo:
                    appRouter.state = .booking
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                        bookingRouter.path = passengerVM.pathBeforeLogin
                        passengerVM.pathBeforeLogin = []
                    }

                case .myBookings:
                    appRouter.state = .home
                    appRouter.activeTab = .bookings

                case .bookingConfirmation:
                    appRouter.state = .bookingconfirmation
                }

            default:
                appRouter.state = .home
            }
        }
    }

    // MARK: - Helpers
    private func handleContinue() {
        let emailTrimmed = viewModel.email.trimmingCharacters(in: .whitespacesAndNewlines)

        viewModel.email = emailTrimmed // 🔥 QUAN TRỌNG

        if emailTrimmed.isEmpty {
            viewModel.emailError = "Email is required"
            return
        }

        if !viewModel.isValidEmail(emailTrimmed) {
            viewModel.emailError = "Enter a valid Email"
            return
        }

        viewModel.emailError = nil
        viewModel.otpCodeType = .signUp
        viewModel.sendOtp()
    }

    private func handelGoogleSignIn() {
        guard let clientID = FirebaseApp.app()?.options.clientID else { return }

        let config = GIDConfiguration(clientID: clientID)
      //  isLoading = true
        GIDSignIn.sharedInstance.configuration = config
        GIDSignIn.sharedInstance.signIn(
            withPresenting: getRootViewController()
        ) { signResult, error in
           // isLoading = false

            if let error = error as NSError? {

                // ✅ FIX: user bấm cancel → KHÔNG show lỗi
                if error.code == GIDSignInError.canceled.rawValue {
                    return
                }

                // ❌ chỉ show lỗi khi thật sự fail
                toastManager.show(
                    type: .error,
                    title: "Google Sign In Failed",
                    message: error.localizedDescription,
                    isError: true
                )
                return
            }

            guard let user = signResult?.user,
                  let idToken = user.idToken else { return }

            viewModel.googleIdToken = idToken.tokenString
            viewModel.googleAccessToken = user.accessToken.tokenString

            Task { await viewModel.loginWithGoogle() }
        }
    }
    
}













