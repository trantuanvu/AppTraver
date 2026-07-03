//
//  SignInViewModel.swift
//  Eluxia
//
//  Created by admin on 7/8/25.
//

import Foundation
import Combine
//import SwiftUICore

enum AuthState: Equatable {
    case idle
    case loading
    case success
    case error(String) // chứa message
}

enum AuthAction {
    case none
    case sendOtp
    case signIn
    case resendOtp
    case signInPassword
    case forgotPassword
    case resetPassword
}

enum Screen {
       case signIn
       case otp
       case fogotPassword
       case siginPassword
       case resetPassword
   }


@MainActor
class SignInViewModel: ObservableObject {
    @Published var email: String = ""
    
    @Published var emailError: String? = nil
    @Published var password: String = ""
    @Published var newpassword: String = ""
    @Published var confirmNewPassword: String = ""
    @Published var isEmailValid: Bool = false
    @Published var isPasswordHidden: Bool = true
    @Published var isNewPasswordHidden: Bool = true
    @Published var isConfirmPasswordHidden: Bool = true
    @Published var isPleaseWait: Bool = false
    @Published var currentTitle: String = ""
    
    @Published var isLoading_signIn: Bool = false
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?
    @Published var isOtpSent = false
    @Published var isVerified = false
    @Published var isSuccess_signinWithOtp = false
    @Published var state: AuthState = .idle
    @Published var currentAction: AuthAction = .none
    @Published var otp: String = ""
    
    @Published var currentScreen: Screen = .signIn
    
    @Published var googleIdToken: String?
    @Published var googleAccessToken: String?
    @Published var applePayload: AppleLoginPayload?
    @Published var isSignInSuccess: Bool = false
    @Published var signInErrorMessage: String?
    @Published var expiresIn: Int? // 🔹 Lưu expiresIn từ API
    @Published var otpCodeType: OtpCodeType = .signUp
    @Published var userSession: UserSession?
    @Published var isGoogleProcessing: Bool = false
    @Published var isAppleProcessing: Bool = false
    @Published var isResendingOtp: Bool = false
    @Published var passwordError: String? = nil
    @Published var successType: TitleCongratulations = .otp
    @Published var isOTPBlocked: Bool = false
    
    private let sendOtpUseCase: SendOtpUseCase
    private let verifyOtpUseCase: VerifyOtpUseCase
    private let signInWithOtpUseCase: SignInWithOtpUseCase
    private let sigInWithPasswordUseCase: SignInWithPasswordUseCase
    private let resetPasswordUseCase: ResetPasswordUseCase
    private let sendOtpNewUseCase = SendOtpNewUseCase()
    private let signInWithPasswordUseCase = SignInWithPasswordUseCase()
    private let resetPasswordNewUseCase: ResetPasswordNewUseCase
        
        init(repository: AuthRepository = AuthRepositoryImpl()) {
            self.sendOtpUseCase = SendOtpUseCase(repository: repository)
            self.verifyOtpUseCase = VerifyOtpUseCase(repository: repository)
            self.signInWithOtpUseCase = SignInWithOtpUseCase(repository: repository)
            self.sigInWithPasswordUseCase = SignInWithPasswordUseCase(repository: repository)
            self.resetPasswordUseCase = ResetPasswordUseCase(repository: repository)
            self.resetPasswordNewUseCase = ResetPasswordNewUseCase(repository: repository)
            
        }
   

    
    func sendOtp(isResend: Bool = false) {
        Task {
            isLoading = true
            isOTPBlocked = false

            if !isResend {
                state = .loading
                currentAction = .sendOtp
            }

            do {
                _ = try await sendOtpNewUseCase.execute(
                    email: normalizedEmail,
                    otpCodeType: .signUp
                )

                if !isResend {
                    state = .success
                }

            } catch let error as APIError {
                let message = mapAPIError(error)
                state = .error(message)   // 🔥 ONLY ONE SOURCE OF TRUTH

            } catch {
                state = .error("Failed to send OTP")
            }

            isLoading = false
        }
    }


    func sendOTP_resetPassWord(isResend: Bool = false) {

        // Validate email
        guard !normalizedEmail.isEmpty else {
            emailError = "Email is required"
            return
        }

        guard isValidEmail(normalizedEmail) else {
            emailError = "Enter a valid Email"
            return
        }

        email = normalizedEmail
        otpCodeType = .resetPassword

        Task {
            isLoading = true
            isOTPBlocked = false

            if !isResend {
                state = .loading
                currentAction = .forgotPassword
                isOtpSent = false
            }

            do {

                _ = try await sendOtpNewUseCase.execute(
                    email: normalizedEmail,
                    otpCodeType: .resetPassword
                )

                // success
                if !isResend {
                    isOtpSent = true
                    state = .success
                }

            } catch let error as APIError {

                // ❌ QUAN TRỌNG: luôn emit error (kể cả resend)
                state = .error(mapAPIError(error))

            } catch {

                state = .error("Network error")
            }

            isLoading = false
        }
    }
    

    func resetPassword() {
        
        email = normalizedEmail
        
        guard !normalizedEmail.isEmpty else {
            state = .error("Email is required")
            return
        }

        guard isValidEmail(normalizedEmail) else {
            state = .error("Enter a valid Email")
            return
        }

        guard newpassword.count >= 8 else {
            state = .error("Password must be at least 8 characters")
            return
        }
        // ✅ FIX ADD HERE (QUAN TRỌNG)
           guard newpassword == confirmNewPassword else {
               state = .error("Passwords do not match")
               return
           }

        Task {
            isLoading = true
            state = .loading
            currentAction = .resetPassword

            do {
                let response = try await resetPasswordNewUseCase.execute(
                    email: normalizedEmail,
                    newPassword: newpassword,
                    confirmNewPassword: confirmNewPassword
                )

                if response.success {
                   
                    state = .success
                } else {
                    state = .error(response.localizedMessage ?? "Reset password failed")
                }

            }
            
            catch let error as APIError {
               state = .error(mapAPIError(error))
           } catch {
               state = .error("Network error")
           }

            isLoading = false
        }
    }

    
    func validateSignIn() -> Bool {
        var isValid = true

        // Email
        let email = normalizedEmail
        if email.isEmpty {
            emailError = "Email is required"
            isValid = false
        } else if !isValidEmail(email) {
            emailError = "Enter a valid Email"
            isValid = false
        } else {
            emailError = nil
        }

        // Password 🔥
        if password.isEmpty {
            passwordError = "Password is required"
            isValid = false
        } else if password.count < 8 {
            passwordError = "Password must be at least 8 characters"
            isValid = false
        } else {
            passwordError = nil
        }

        return isValid
    }
    
  
    @MainActor
    func verifyOtp() async {
        guard otp.count == 6 else { return }

        state = .loading
        errorMessage = nil

        let request = VerifyOtpNewRequest(
            otpCode: otp,
            email: normalizedEmail,
            otpCodeType:  otpCodeType.rawValue
        )

        do {
            let response = try await verifyOtpUseCase.execute(request: request)
  
            if let data = response.data, data.isOtpMatching {

                // ✅ CHỈ LOGIN KHI SIGN IN OTP
                if otpCodeType == .signUp {

                   // await TokenManager.shared.clearTokens()

                    await TokenManager.shared.updateTokens(
                        access: data.accessToken,
                        refresh: nil
                    )

                    userSession?.login(from: data)
                }

                // ✅ RESET PASSWORD FLOW KHÔNG LOGIN
                state = .success
            }
        

        } catch let error as APIError {
            // ✅ CHỈ 1 TOAST – ĐÚNG localizedMessage
            state = .error(mapAPIError(error))

        } catch {
            state = .error("OTP verification failed.")
        }
    }

    
    func signInWithOtp() async {
        email = normalizedEmail
        guard !normalizedEmail.isEmpty, !otp.isEmpty else {

                return
            }

        isLoading_signIn = true
        isSuccess_signinWithOtp = false
        state = .loading
            do {
                let response = try await signInWithOtpUseCase.execute(email: normalizedEmail, otpCode: otp)
                if response.isSuccess, let tokenData = response.data {
                    await TokenManager.shared.updateTokens(
                        access: tokenData.accessToken,
                        refresh: tokenData.refreshToken
                    )
                    state = .success
                    currentAction = .signIn
                    isSuccess_signinWithOtp = true
                 
                    print("✅ Success SignIn WithOtp :", response.isSuccess, response.message)
                } else {

                    isSuccess_signinWithOtp = false
                    print("❌ Error:", response.message)
                    state = .error(response.message)
                  //  isLoading = false
                }
            }
        

        
        catch let error as APIError {
           isSuccess_signinWithOtp = false
           state = .error(mapAPIError(error))
       } catch {
           state = .error("Network error")
       }
        
        isLoading_signIn = false
        
        }
    

    
    func signInWithPassword() async {
        // 🔥 CHỈ CHECK KHI BẤM BUTTON

        guard validateSignIn() else { return }

        isLoading_signIn = true
        state = .loading
        signInErrorMessage = nil

        do {
            let response = try await signInWithPasswordUseCase.execute(email: normalizedEmail, password: password)

            if response.success, let tokenData = response.data {
              //  await TokenManager.shared.clearTokens()
                await TokenManager.shared.updateTokens(
                    access: tokenData.accessToken,
                    refresh: nil,
                  
                )
                // 🔹 Lưu expiresIn vào ViewModel để view sử dụng
                self.expiresIn = tokenData.expiresIn
                state = .success
                isSignInSuccess = true
                print("✅ Sign in success:", tokenData.userName)
                // ✅ THÊM

                
                // ✅ FIX: persist session như Google/OTP
                userSession?.login(
                    from: VerifyOtpNewResponseData(
                        accessToken: tokenData.accessToken,
                        tokenType: nil,
                        expiresIn: tokenData.expiresIn,
                        userId: tokenData.userId,
                        userName: tokenData.userName,
                        userEmail: tokenData.userEmail,
                        isOtpMatching: true
                    )
                )
              
                
            } else {
                signInErrorMessage = response.localizedMessage ?? response.message ?? "Sign in failed"
                state = .error(signInErrorMessage!)
                print("❌ Sign in failed:", signInErrorMessage!)
            }
        }
        

        
           catch let error as APIError {
               let message = mapAPIError(error)
                 state = .error(message)
                 signInErrorMessage = message
               
         } catch {
           state = .error("Network error")
        }

        

        isLoading_signIn = false
    }
    
    @MainActor
    func loginWithGoogle() async {
        guard let accessToken = googleAccessToken,
              let idToken = googleIdToken else {
            print("❌ Google tokens not available")
            return
        }

        isGoogleProcessing = true
        state = .loading
        currentAction = .signIn   // 🔥 QUAN TRỌNG

        do {
            let response = try await GoogleLoginUseCase()
                .execute(accessToken: accessToken, idToken: idToken)

            // ✅ LƯU TOKEN
          //  await TokenManager.shared.clearTokens()
            await TokenManager.shared.updateTokens(
                access: response.data!.accessToken,
                refresh: nil
            )

            print("✅ Google Login Success:", response.data!.userName)
            
            // ✅ THÊM DÒNG NÀY
            if let data = response.data {
                userSession?.login(
                    from: VerifyOtpNewResponseData(
                        accessToken: data.accessToken,
                        tokenType: nil,
                        expiresIn: data.expiresIn,
                        userId: data.userId,
                        userName: data.userName,
                        userEmail: data.userEmail,
                        isOtpMatching: true
                    )
                )
            }

            state = .success       // 🔥 View sẽ xử lý điều hướng

        } catch let error as APIError {
            state = .error(mapAPIError(error))
        } catch {
            state = .error("Google login failed.")
        }

        isGoogleProcessing = false
    }

    @MainActor
    func loginWithApple() async {

        guard let payload = applePayload else {

            state = .error("Apple payload missing")

            return
        }
        isAppleProcessing = true
        state = .loading
        currentAction = .signIn
        defer {
               isAppleProcessing = false
               applePayload = nil
           }

        // ✅ split fullname
        let nameParts =
        payload.fullName.split(separator: " ")

        let firstName =
        nameParts.first.map(String.init) ?? ""

        let lastName =
        nameParts.dropFirst().joined(separator: " ")

        let request = AppleLoginRequest(

            authorizationCode: payload.authorizationCode,

            identityToken: payload.idToken,

            email: payload.email,

            firstName: firstName,

            lastName: lastName
        )

        do {

            let response =
            try await AppleLoginUseCase()
                .execute(request: request)

            guard let data = response.data else {
                isAppleProcessing = false
                applePayload = nil
                state = .error("Invalid response")
                

                return
            }

            // ✅ CLEAR OLD TOKEN

           // await TokenManager.shared.clearTokens()

            // ✅ SAVE TOKEN

            await TokenManager.shared.updateTokens(
                access: data.accessToken,
                refresh: nil
            )

            // ✅ SAVE SESSION

            userSession?.login(
                from: VerifyOtpNewResponseData(
                    accessToken: data.accessToken,
                    tokenType: data.tokenType,
                    expiresIn: data.expiresIn,
                    userId: data.userId,
                    userName: data.userName,
                    userEmail: data.userEmail,
                    isOtpMatching: true
                )
            )

            print("✅ APPLE LOGIN SUCCESS")

            state = .success

        } catch let error as APIError {

            state = .error(
                mapAPIError(error)
            )

        } catch {

            state = .error(
                "Apple login failed"
            )
        }
    }
    

    
    func validateEmail() {
        let email = normalizedEmail

        if email.isEmpty {
            emailError = "Email is required"
            isEmailValid = false
        } else if !isValidEmail(email) {
            emailError = "Enter a valid Email"
            isEmailValid = false
        } else {
            emailError = nil
            isEmailValid = true
        }
    }
    
    func validateEmailBeforeSubmit() -> Bool {
        email = normalizedEmail
        let email = normalizedEmail

        if email.isEmpty {
            emailError = "Email is required"
            return false
        }

        if !isValidEmail(email) {
            emailError = "Enter a valid Email"
            return false
        }

        emailError = nil
        return true
    }


     func isValidEmail(_ email: String) -> Bool {
        let regex = #"^[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$"#
        return NSPredicate(format: "SELF MATCHES %@", regex).evaluate(with: email)
    }
    
    private func mapAPIError(_ error: APIError) -> String {

        // reset state trước mỗi lần handle error
        isOTPBlocked = false

        switch error {

        case .api(let dto):

            // =====================================================
            // ✅ OTP BLOCKED
            // API:
            // code = TOO_MANY_OTP_REQUESTS
            // errors[0].code = E2000407
            // =====================================================

            let isBlockedByRootCode =
                dto.code == "TOO_MANY_OTP_REQUESTS"

            let isBlockedByErrorCode =
                dto.errors?.contains(where: {
                    $0.code == "E2000407"
                }) == true

            if isBlockedByRootCode || isBlockedByErrorCode {
                isOTPBlocked = true
            }

            // =====================================================
            // ✅ PRIORITY localizedMessage
            // =====================================================

            if let localizedMessage = dto.localizedMessage,
               !localizedMessage.isEmpty {
                return localizedMessage
            }

            if let firstError = dto.errors?.first {

                if !firstError.localizedMessage!.isEmpty {
                    return firstError.localizedMessage!
                }

                return firstError.message!
            }

            return dto.message ?? "Unknown error"

        case .custom(let message):

            let lower = message.lowercased()

            // ✅ detect OTP block bằng message
            if lower.contains("too many otp") ||
               lower.contains("try again after") {

                isOTPBlocked = true
            }

            return message

        case .unauthorized:
            return "Unauthorized. Please login again."

        case .notFound:
            return "Resource not found."

        case .serverError:
            return "Server error. Please try again later."

        case .decodingError:
            return "Data processing error."
        }
    }

    
    private var normalizedEmail: String {
        email.trimmingCharacters(in: .whitespacesAndNewlines)
    }

}
