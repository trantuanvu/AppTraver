

//
//  OTPView.swift
//  Eluxia
//

import SwiftUI
import Firebase
import FirebaseAuth
import GoogleSignIn

struct OTPView: View {

    // MARK: - Dependencies
    @EnvironmentObject var toastManager: ToastManager
    @EnvironmentObject var viewModel: SignInViewModel
    @EnvironmentObject var appRouter: AppRouter
    @Binding var path: [RouterFlowSignIn]
    @Environment(\.dismiss) var dismiss

    // MARK: - Local State
    @State private var forceInvalidTick = false
    @State private var clearTick = false
    @State private var isLoadingGoogle = false
    @StateObject private var appleLoginManager = AppleLoginManager()

    // MARK: - UI

    var body: some View {

        let isFromForgotPassword = viewModel.currentAction == .forgotPassword

        ZStack(alignment: .top) {

            Color(hex: "#FFFFFF")
                .ignoresSafeArea()
                .contentShape(Rectangle())

            DisableKeyboardAvoidance()
      
                VStack(spacing: 0) {
                    
                    // ===== Custom Header =====
                    HStack {
                        
                        Button {
                            if !path.isEmpty {
                                path.removeLast()
                            }
                        } label: {
                            Image(systemName: "chevron.left")
                                .font(.system(size: 18, weight: .semibold))
                                .foregroundColor(Color(hex: "#345091"))
                                .frame(width: 44, height: 44)
                                .background(
                                    RoundedRectangle(cornerRadius: 12)
                                        .fill(Color(hex: "#ECF4FB"))
                                )
                        }
                        .buttonStyle(.plain)
                        
                        Spacer()
                        
                        Text(
                            viewModel.currentTitle.isEmpty
                            ? "Sign in with OTP"
                            : viewModel.currentTitle
                        )
                        .font(.system(size: 24, weight: .semibold))
                        .foregroundColor(Color(hex: "#345091"))
                        
                        Spacer()
                        Color.clear.frame(width: 44, height: 44)
                    }
                    .padding(.horizontal, 30)
                    .padding(.top, 30)
                    
                    VStack {
                        
                        Image("Illustration")
                            .resizable()
                            .aspectRatio(contentMode: .fit)
                            .frame(width: 200, height: 190)
                            .padding(.top, 24)
                        
                        if viewModel.currentTitle == "Sign in with OTP" {
                            
                            Text(" Enter the OTP provided in the email sent to")
                                .foregroundColor(Color(hex: "#0F1330"))
                                .multilineTextAlignment(.center)
                                .font(.system(size: 14))
                                .padding(.top, 8)
                            
                            Text("\(viewModel.email)")
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundColor(Color(hex: "#0F1330"))
                                .multilineTextAlignment(.center)
                            
                        } else {
                            Text("Verification code has been sent to email:")
                                .foregroundColor(Color(hex: "#0F1330"))
                                .multilineTextAlignment(.center)
                                .font(.system(size: 14))
                                .padding(.top, 8)
                            
                            Text("\(viewModel.email),")
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundColor(Color(hex: "#0F1330"))
                                .multilineTextAlignment(.center)
                            
                            Text("please enter the code to verify your account.")
                                .foregroundColor(Color(hex: "#0F1330"))
                                .multilineTextAlignment(.center)
                                .font(.system(size: 14))
                                .padding(.bottom, 8)
                            
                        }
                        
                        if !viewModel.isOTPBlocked {
                            VerificationField(
                                type: .six,
                                style: .roundedBorder,
                                value: $viewModel.otp,
                                onChange: { otp in
                                    otp.count == 6 ? .valid : .typing
                                },
                                forceInvalidTick: $forceInvalidTick,
                                clearTick: $clearTick,
                                onResend: {
                                    switch viewModel.currentAction {
                                    case .sendOtp:
                                        viewModel.sendOtp(isResend: true)
                                    case .forgotPassword:
                                        viewModel.sendOTP_resetPassWord(isResend: true)
                                    default:
                                        break
                                    }
                                }
                            )
                         
                            .padding(.top, 8)
                            
                            Button(action: verifyOTP) {
                                ZStack {
                                    if viewModel.state == .loading {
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
                                .frame(maxWidth: .infinity)
                                .frame(height: 50)
                                .contentShape(Rectangle())
                                
                            }
                            .disabled(viewModel.otp.count != 6 || viewModel.state == .loading)
                            .background(
                                viewModel.state == .loading
                                ? Color(hex: "#A1A1AA")
                                : Color(hex: "#3A6BB2")
                                    .opacity(viewModel.otp.count == 6 ? 1 : 0.4) // 🔥 FIX
                            )
                            .animation(.easeInOut(duration: 0.2), value: viewModel.otp.count)
                            .foregroundColor(.white)
                            .cornerRadius(12)
                            .padding(.top, 12)
                            .buttonStyle(.plain)
                            
                            OrDivider()
                                .padding(.vertical, 14)
                                .padding(.bottom,3)
                        }
                        
                        if !isFromForgotPassword {
                            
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
                            
                            
                            // ===== Google button (FIXED STYLE) =====
                            Button(action: handelGoogleSignIn) {
                                HStack(spacing: 10) {
                                    Image("google_logo")
                                        .resizable()
                                        .frame(width: 35, height: 35)
                                    
                                    Text("Continue with Google")
                                        .font(.system(size: 16, weight: .semibold))
                                }
                                .frame(maxWidth: .infinity)
                                .frame(height: 50)
                                .contentShape(Rectangle())
                                
                            }
                            .background(Color.white)
                            .foregroundColor(Color(hex: "#3A6BB2"))
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(Color(hex: "#3A6BB2"), lineWidth: 1)
                            )
                            .cornerRadius(12)
                            .buttonStyle(.plain)
                            
                            // ===== Password button (FIXED STYLE) =====
                            Button {
                               // viewModel.currentTitle = "Sign in with password"
                                path.append(.signInwithPassword)
                               
                            } label: {
                                Text("Continue with password")
                                    .font(.system(size: 16, weight: .semibold))
                                    .foregroundColor(Color(hex: "#3A6BB2"))
                                    .frame(maxWidth: .infinity)   // 🔥 FIX
                                    .frame(height: 50)
                                    .contentShape(Rectangle())
                            }
                            .background(Color.white)
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(Color(hex: "#3A6BB2"), lineWidth: 1)
                            )
                            .cornerRadius(12)
                            .padding(.top, 10)
                            .buttonStyle(.plain)
                     
                            
                        } else {
                            
                            HStack {
                                Spacer()
                                
                                Text("Back to")
                                    .font(.system(size: 14))
                                    .foregroundColor(Color(hex: "#0F1330"))
                                
                                Text("Sign in")
                                    .font(.system(size: 16, weight: .semibold))
                                    .foregroundColor(Color(hex: "#F59E0B"))
                                    .padding(.vertical, 6)        // 🔥 tăng tap area
                                    .contentShape(Rectangle())
                                    .onTapGesture {
                                        path.removeAll()
                                    }
                                
                                Spacer()
                            }
                            .padding(.bottom, 24)
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 35)
                }
         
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
        // Appble flow:
        .onAppear {

            print("OTPBlocked:",viewModel.isOTPBlocked)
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
        .onChange(of: viewModel.state) { state in
            switch state {

            case .error(let message):

                toastManager.show(
                    type: .error,
                    title: "Error!",
                    message: message,
                    isError: true
                )

                // ✅ DELAY RESET
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                          viewModel.state = .idle
                    }

            case .success:
           
                break

            default:
                break
            }
        }
        .contentShape(Rectangle())
        .onTapGesture {
            UIApplication.shared.sendAction(
                #selector(UIResponder.resignFirstResponder),
                to: nil,
                from: nil,
                for: nil
            )
        }
        .allowsHitTesting(
            !viewModel.isGoogleProcessing &&
            !viewModel.isAppleProcessing
        )
        .navigationBarHidden(true)
        .ignoresSafeArea(.keyboard, edges: .bottom)
        .keyboardDismissOnTapBackground()
        .onAppear {
            viewModel.otp = ""
            forceInvalidTick = false
            clearTick.toggle()
    
        }
    }

    // MARK: - OTP Verify
    private func verifyOTP() {
        Task {
            guard viewModel.otp.count == 6 else { return }
            await viewModel.verifyOtp()

            switch viewModel.state {
            case .success:
                if viewModel.currentAction == .sendOtp {
                    viewModel.currentTitle = TitleCongratulations.otp.title
                    viewModel.successType = .otp
                    path.append(.congratulation)
                 
                   
                } else if viewModel.currentAction == .forgotPassword {
                    path.append(.setNewPassword)
                
                }
                viewModel.state = .idle
                

            default:
                break
            }
        }
    }
    
    private func handelGoogleSignIn() {
        guard let clientID = FirebaseApp.app()?.options.clientID else { return }

        let config = GIDConfiguration(clientID: clientID)
      //  isLoading = true
        GIDSignIn.sharedInstance.configuration = config

        GIDSignIn.sharedInstance.signIn(
            withPresenting: getRootViewController()
        ) { signResult, error in
          //  isLoading = false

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
    
    private func handleAppleLogin() {

        print("🍎 BUTTON APPLE TAPPED")

        appleLoginManager.startLogin()
    }
    
    
}
