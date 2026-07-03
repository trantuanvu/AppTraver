

import SwiftUI

struct SetnewPasswordView: View {

    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var viewModel: SignInViewModel
    @Binding var path: [RouterFlowSignIn]
    @EnvironmentObject var toastManager: ToastManager

    @FocusState private var isPasswordFocused: Bool
   

    var body: some View {
        ZStack {
            Color.white
                 .ignoresSafeArea()

             DisableKeyboardAvoidance()
        
        VStack(spacing: 0) {
            
            // 🔥 FIX: Custom Header giống OTPView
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
                                .fill(Color(hex: "#ECF4FB")) // 🔥 FIX đồng bộ màu
                        )
                }
                .buttonStyle(.plain)
                
                Spacer()
                
                Text("Set new password") // 🔥 FIX TITLE
                    .font(.system(size: 24, weight: .semibold)) // 🔥 FIX SIZE
                    .foregroundColor(Color(hex: "#345091"))
                
                Spacer()
                
                Color.clear.frame(width: 44, height: 44)
            }
            .padding(.horizontal, 20)
            .padding(.top, 8)
            
            // MARK: - Content
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    
                    Text("Enter your new password.\nIt must be at least 8 characters.") // 🔥 FIX xuống dòng đúng chỗ
                        .font(.system(size: 14))
                        .foregroundColor(Color(hex: "#0F1330"))
                        .multilineTextAlignment(.center) // 🔥 FIX căn giữa text
                        .frame(maxWidth: .infinity) // 🔥 FIX cho nó chiếm full width để center đúng
                        .padding(.top, 30) // 🔥 FIX top = 20
                        .padding(.bottom, 20) // 🔥 FIX bottom = 20
                    
                    // MARK: - New Password
                    Text("New password")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(Color(hex: "#0F1330"))
                    
                    PasswordField(
                        text: $viewModel.newpassword,
                        isHidden: $viewModel.isNewPasswordHidden,
                        placeholder: "New password"
                    )
                    .frame(height: 50)
                    .focused($isPasswordFocused)
                    
                    // MARK: - Confirm Password
                    Text("Confirm new password")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(Color(hex: "#0F1330"))
                    
                    PasswordField(
                        text: $viewModel.confirmNewPassword,
                        isHidden: $viewModel.isConfirmPasswordHidden,
                        placeholder: "Confirm new password"
                    )
                    .frame(height: 50)
                    
                    // MARK: - Confirm Button
                    Button {
                        if viewModel.newpassword != viewModel.confirmNewPassword {
                            toastManager.show(
                                type: .error,
                                title: "Error!",
                                message: "Passwords are not matched.",
                                isError: true
                            )
                        } else {
                            viewModel.resetPassword()
                        }
                    } label: {
                        
                        ZStack {
                            
                            if viewModel.isLoading {
                                HStack(spacing: 8) {
                                    CustomSpinner(size: 18, lineWidth: 2.5, color: .white)
                                    Text("Please wait")
                                        .fontWeight(.semibold)
                                }
                            } else {
                                Text("Confirm")
                                    .font(.system(size: 16, weight: .semibold))
                            }
                        }
                        .frame(maxWidth: .infinity)
                        .frame(height: 50)
                        .contentShape(Rectangle())
                    }
                    .background(
                        viewModel.isLoading
                        ? Color(hex: "#A1A1AA")
                        : Color(hex: "#3A6BB2")
                            .opacity(isFormValid ? 1 : 0.5)
                    )
                    .foregroundColor(.white)
                    .cornerRadius(12)
                    .disabled(!isFormValid)
                    .padding(.top, 8)
                    .buttonStyle(.plain)
                    
                    // MARK: - Back to Sign in
                    HStack(spacing: 4) {
                        Spacer()
                        Text("Back to")
                            .font(.system(size: 14))
                            .foregroundColor(Color(hex: "#0F1330"))
                        
                        Text("Sign in")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(Color(hex: "#F59E0B"))
                            .padding(.vertical, 6)        // 🔥 tăng vùng tap
                            .contentShape(Rectangle())
                            .onTapGesture {
                                path.removeAll()
                            }
                        Spacer()
                    }
                    .padding(.top, 12)
                    
                    Spacer(minLength: 20)
                }
                .padding(.horizontal, Layout.horizontal)
                .padding(.bottom, 24)
            }
        }
    }
        // 🔥 Keyboard xử lý chuẩn
        .ignoresSafeArea(.keyboard, edges: .bottom)
        .keyboardDismissOnTapBackground()
        .navigationBarHidden(true)
        .onAppear {

            viewModel.newpassword = ""
            viewModel.confirmNewPassword = ""

            viewModel.isNewPasswordHidden = true
            viewModel.isConfirmPasswordHidden = true
        }
        // MARK: - State (GIỮ NGUYÊN LOGIC)
        .onChange(of: viewModel.state) { _, newState in
            switch newState {
            case .success:

                  viewModel.currentTitle = TitleCongratulations.newPassword.title
                  viewModel.successType = .newPassword
                  path.append(.congratulation)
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
    }

    // MARK: - Validation
    private var isFormValid: Bool {
        viewModel.newpassword.count >= 8 &&
        viewModel.confirmNewPassword.count >= 8
    }
}
