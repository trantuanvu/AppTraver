




import SwiftUI

struct ForgotPasswordView: View {

    // MARK: - ENV
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var viewModel: SignInViewModel
    @EnvironmentObject var toastManager: ToastManager
    @Binding var path: [RouterFlowSignIn]

    // MARK: - FOCUS
    @FocusState private var isEmailFocused: Bool

    var body: some View {

        ZStack {

            // ===== BACKGROUND =====
            Color.white
                .ignoresSafeArea()
                .contentShape(Rectangle())
                .onTapGesture {
                    dismissKeyboard()
                }

            VStack(spacing: 0) {

                // =========================
                // CUSTOM HEADER (GIỐNG SignInPasswordView)
                // =========================
                HStack {

                    Button {
                        if !path.isEmpty {
                            path.removeLast()
                        } else {
                            dismiss()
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

                    Text("Forgot password?")
                        .font(.system(size: 24, weight: .semibold))
                        .foregroundColor(Color(hex: "#345091"))

                    Spacer()

                    // giữ layout cân giữa
                    Color.clear.frame(width: 44, height: 44)
                }
                .padding(.horizontal, 20)
                .padding(.top, 8)

                // =========================
                // CONTENT
                // =========================
                VStack(alignment: .leading) {

                    Text("Please enter the email address you used to register, we’ll send you a verification to reset your password.")
                        .foregroundColor(Color(hex: "#0F1330"))
                        .font(.system(size: 14))
                        .padding(.top, 40)

                    Text("Email")
                        .foregroundColor(Color(hex: "#0F1330"))
                        .font(.system(size: 14, weight: .medium))
                        .padding(.top, 20)

                    LoginTextField(
                        icon: "",
                        placeholder: "example@email.com",
                        text: $viewModel.email,
                        emailError: $viewModel.emailError
                    )
                    .focused($isEmailFocused)
                    .onChange(of: viewModel.email) { _, newValue in
                        if !newValue.isEmpty {
                            viewModel.validateEmail()
                        } else {
                            viewModel.emailError = nil // 🔥 clear error khi user xoá
                        }
                    }

                    // ===== SEND CODE =====
                    Button {
                        dismissKeyboard()
                        DispatchQueue.main.async {  // 🔥 QUAN TRỌNG
                            viewModel.email = viewModel.email
                                .trimmingCharacters(in: .whitespacesAndNewlines)
                              viewModel.currentAction = .forgotPassword
                              viewModel.otpCodeType = .resetPassword
                            if !viewModel.validateEmailBeforeSubmit() {
                                return
                            }

                            viewModel.sendOTP_resetPassWord()
                          }
                        
                       
                        
                    } label: {
                        ZStack {
                            if viewModel.isLoading {
                                HStack(spacing: 10) {
                                    CustomSpinner(size: 18, lineWidth: 2.5, color: .white)
                                    Text("Please wait")
                                        .fontWeight(.semibold)
                                }
                            } else {
                                Text("Send code")
                                    .font(.system(size: 16, weight: .semibold))
                            }
                        }
                        .frame(height: 50)
                        .frame(maxWidth: .infinity)
                        .contentShape(Rectangle())
                    }
                   // .disabled(!viewModel.isEmailValid)
                    .background(
                        viewModel.isLoading
                        ? Color(hex: "#A1A1AA")
                        : Color(hex: "#3A6BB2")
                            
                    )
                    .foregroundColor(.white)
                    .cornerRadius(12)
                    .padding(.top, 10)
                    .buttonStyle(.plain)

                    // ===== BACK TO SIGN IN =====
                    HStack {
                        Spacer()

                        Text("Back to")
                            .font(.system(size: 14))
                            .foregroundColor(Color(hex: "#0F1330"))

                        Text("Sign in")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(Color(hex: "#F59E0B"))
                            .onTapGesture {
                                path.removeAll()
                            }

                        Spacer()
                    }
                    .padding(.top, 16)

                    Spacer()
                }
                .padding(.horizontal, 30)

                Spacer()
            }
        }
        .ignoresSafeArea(.keyboard)
        .navigationBarHidden(true)
        DisableKeyboardAvoidance()

        // ===== STATE HANDLING =====
        .onChange(of: viewModel.state) { _, newState in
            switch newState {

            case .success:
                path.append(.signInwithOTP)
                viewModel.currentTitle = "Input OTP code"
                viewModel.currentScreen = .otp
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

        .onAppear {
           // viewModel.email = ""
            viewModel.emailError = nil
        }
    }

    // MARK: - KEYBOARD
    private func dismissKeyboard() {
        isEmailFocused = false
        UIApplication.shared.sendAction(
            #selector(UIResponder.resignFirstResponder),
            to: nil,
            from: nil,
            for: nil
        )
    }
}
