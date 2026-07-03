


import SwiftUI
import GoogleSignIn
import FirebaseAuth
import Firebase

struct SignInPasswordView: View {

    // MARK: - ENV
    @EnvironmentObject var toastManager: ToastManager
    @EnvironmentObject var viewModel: SignInViewModel
    @Environment(\.dismiss) var dismiss
    @Binding var path: [RouterFlowSignIn]
    @Environment(\.horizontalSizeClass) private var hSize


    // MARK: - FOCUS
    @FocusState private var focusedField: Field?
    @StateObject private var appleLoginManager = AppleLoginManager()
    private enum Field {
        case email
        case password
    }

    var body: some View {

        ZStack {
        
            // ===== BACKGROUND + TAP NGOÀI TẮT KEYBOARD =====
            Color(hex: "#FFFFFF")
                .ignoresSafeArea()
                .contentShape(Rectangle())
                .onTapGesture {
                    dismissKeyboard()
                }
            DisableKeyboardAvoidance() // 🔥 CHỐT – KHÔNG ĐẨY VIEW
            VStack(spacing: 0) {
                // ===== CUSTOM HEADER =====
                HStack {

                       Button {
                          // dismiss()
                           if !path.isEmpty {
                                   path.removeLast()
                               } else {
                                  // path.removeAll()   // 🔥 QUAY VỀ ROOT
                                   path.append(.signInwithOTP)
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

                       Spacer()

                       Text("Sign in with password")
                           .font(.system(size: 20, weight: .semibold))
                           .foregroundColor(Color(hex: "#345091"))

                       Spacer()

                       Color.clear.frame(width: 44, height: 44)
                   }

            
                .padding(.horizontal, Layout.horizontal)
                .padding(.top, 12)
                .padding(.bottom, 10)
            


                // ===== HEADER IMAGE =====
                Image("humanpassword")
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(width: 200, height: 180)
                    .padding(.top, 20)
                    .padding(.bottom,40)
                    .onTapGesture {
                        dismissKeyboard()
                    }

                // ===== FORM =====
                VStack(alignment: .leading, spacing: 8) {

                    // Email
                    Text("Email")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(Color(hex: "#0F1330"))

                    LoginTextField(
                        icon: "",
                        placeholder: "example@email.com",
                        text: $viewModel.email,
                        emailError: $viewModel.emailError
                    )
                    .focused($focusedField, equals: .email)

                    // Password
                    Text("Password")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(Color(hex: "#0F1330"))
                        .padding(.top, 4)

                    PasswordField(
                        text: $viewModel.password,
                        isHidden: $viewModel.isPasswordHidden,
                        placeholder: "Password",
                        error: viewModel.passwordError
                    )
                   // .frame(height: 50)
                    .focused($focusedField, equals: .password)
                    // Forgot
                    HStack {
                        Spacer()
                        Text("Forgot password?")
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundColor(Color(hex: "#345091"))
                            .padding(.vertical, 8)
                            .contentShape(Rectangle()) 
                            .onTapGesture {
                                dismissKeyboard()
                                path.append(.forgotPassword)
                            }
                    }
                    .padding(.top, 2)

                    // Continue
                    Button {
                        dismissKeyboard()
                        viewModel.currentAction = .signInPassword
                        Task { await viewModel.signInWithPassword() }
                    } label: {
                        ZStack {
                            
                            if viewModel.isLoading_signIn {
                                HStack(spacing: 8) {
                                    CustomSpinner(
                                        size: 18,
                                        lineWidth: 2.5,
                                        color: .white
                                    )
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
                    .background(
                        viewModel.isLoading_signIn
                        ? Color(hex: "#A1A1AA")
                        : Color(hex: "#3A6BB2")
                            
                    )
                    .foregroundColor(.white)
                    .cornerRadius(12)
                    .disabled(viewModel.isLoading_signIn)
                    .buttonStyle(.plain)

                    // OR
                    OrDivider()
                        .padding(.vertical, -10)
                        .padding(.top,20)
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
                    Button(action: handelGoogleSignIn) {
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
                        .background(Color.white)
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(Color(hex: "#3A6BB2"), lineWidth: 1)
                        )
        
                    }
                   
                    .background(Color.white)
                    .cornerRadius(12)
                    .buttonStyle(.plain)
                    .padding(.top,8)
                    
                    // OTP
                    Button {
                        dismissKeyboard()
                        path.removeAll()
                    } label: {
                        Text("Continue with OTP")
                            .font(.system(size: 16, weight: .semibold))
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
                    .padding(.top, 4)
                    .buttonStyle(.plain)
                }
           
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, Layout.horizontal)
                .padding(.bottom,30)

              
            }
            
        }
        // 🔥 CHỐT: KHÔNG BAO GIỜ ĐẨY VIEW KHI KEYBOARD HIỆN
        .ignoresSafeArea(.keyboard)
        .navigationBarHidden(true)

        .overlay {
            if viewModel.isGoogleProcessing {
                FullscreenLoadingView(
                    message: "Signing in with Google...",
                    subtitle: "Please wait a moment"
                )
                .ignoresSafeArea()
                .zIndex(9999)
            }
            
            // ✅ APPLE
            if viewModel.isAppleProcessing {

                FullscreenLoadingView(
                    message: "Signing in with Apple...",
                    subtitle: "Please wait a moment"
                )
                .ignoresSafeArea()
                .zIndex(9999)
            }
            
        }
        .allowsHitTesting(
            !viewModel.isGoogleProcessing &&
            !viewModel.isAppleProcessing
        )
        .onChange(of: viewModel.password) { _ in
            viewModel.passwordError = nil
        }
        
        .onChange(of: viewModel.state) { state in
            switch state {
            case .success:
                // 🔥 PUSH MÀN SAU LOGIN THÀNH CÔNG
                viewModel.currentTitle = TitleCongratulations.signInPassword.title
                viewModel.successType = .signInPassword
                viewModel.state = .idle
                path.append(.congratulation)
             

            case .error(let message):
                toastManager.show(
                    type: .error,
                    title: "Sign in failed",
                    message: message,
                    isError: true
                )
                viewModel.state = .idle

            default:
                break
            }
        }
        .onAppear {
            viewModel.password = ""
            viewModel.isPasswordHidden = true   // optional: reset eye icon
        }
        // Appble flow:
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

        
    }
   
    // ✅ SAFE AREA TOP
    private var topSafeArea: CGFloat {
        UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .first?
            .windows
            .first?
            .safeAreaInsets.top ?? 0
    }



    private func handelGoogleSignIn() {
        guard let clientID = FirebaseApp.app()?.options.clientID else { return }

        let config = GIDConfiguration(clientID: clientID)
       // isLoading = true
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

    // MARK: - KEYBOARD
    private func dismissKeyboard() {
        focusedField = nil
        UIApplication.shared.sendAction(
            #selector(UIResponder.resignFirstResponder),
            to: nil,
            from: nil,
            for: nil
        )
    }
}

