//
//  AuthRepositoryImpl.swift
//  Eluxia
//
//  Created by admin on 19/8/25.
//

import Foundation

protocol AuthRepository {
    func sendOtp(email: String, otpCodeType: String,emailType:String) async throws -> SendOtpResponse
   // func verifyOtp(email: String, code: String, rememberMe: Bool) async throws -> VerifyOtpResponse
    func signInWithOtp(email: String, otpCode: String) async throws -> SignInResponse
   // func signInWithPassword(email: String, password: String) async throws -> SignInResponse
    func signInWithPassword(email: String, password: String) async throws -> SignInWithPasswordResponse
    func resetPassword(email:String,oldPassword:String,newPassword:String,confirmNewPassword:String) async throws -> SendOtpResponse
    func verifyOtpNew(request: VerifyOtpNewRequest) async throws -> VerifyOtpNewResponse
    func loginWithGoogle(request: GoogleLoginRequest) async throws -> GoogleLoginResponse
    func resetPasswordNew(email: String, newPassword: String,confirmNewPassword: String) async throws -> ResetPasswordNewResponse
    func loginWithApple(request: AppleLoginRequest) async throws -> AppleLoginResponse
}

struct AuthRepositoryImpl: AuthRepository {
   
    func sendOtp(email: String, otpCodeType: String,emailType:String) async throws -> SendOtpResponse {
        let request = SendOtpRequest(email: email, otpCodeType: otpCodeType,emailType: emailType)
        let resource = Resource<SendOtpResponse>(
            path: "auth/signin/otp/start",
            method: .post,
            body: request, // ✅ Truyền thẳng Encodable struct
            authorized: true
        )
        return try await APIService.shared.request(resource, useAuthen: true) // ✅ FIX
    }
    

    
    func verifyOtpNew(request: VerifyOtpNewRequest) async throws -> VerifyOtpNewResponse {
           let resource = Resource<VerifyOtpNewResponse>(
               path: "auth/devices/otp/verification",
               method: .post,
               body: request,
               authorized: true
           )
        return try await APIService.shared.request(resource, useAuthen: true) // ✅ FIX
       }
    
    func signInWithOtp(email: String, otpCode: String) async throws -> SignInResponse {
           let request = SignInWithOtpRequest(email: email, otpCode: otpCode)
           let resource = Resource<SignInResponse>(
               path: "auth/signinWithOtp",
               method: .post,
               body: request,
               authorized: true
           )
           return try await APIService.shared.request(resource)
       }
    

    
    func resetPassword(email: String, oldPassword: String, newPassword: String, confirmNewPassword: String) async throws -> SendOtpResponse {
        let request = ResetPasswordRequest(email: email, oldPassword: oldPassword, newPassword: newPassword, confirmNewPassword: confirmNewPassword)
        let resource = Resource<SendOtpResponse>(
            path: "auth/resetPassword",
            method: .post,
            body: request,
            authorized: true
        )
        return try await APIService.shared.request(resource)
    }
    
    func resetPasswordNew(email: String, newPassword: String,confirmNewPassword: String) async throws -> ResetPasswordNewResponse {
        let request = ResetPasswordNewRequest(
            email: email,
            newPassword: newPassword,
            confirmNewPassword: confirmNewPassword
        )

        let resource = Resource<ResetPasswordNewResponse>(
            path: "auth/devices/reset-password",
            method: .post,
            body: request,
            authorized: true
        )

        return try await APIService.shared.request(resource, useAuthen: true)
    }

}


extension AuthRepositoryImpl {
    func loginWithGoogle(request: GoogleLoginRequest) async throws -> GoogleLoginResponse {
        let resource = Resource<GoogleLoginResponse>(
            path: "auth/devices/login/google",
            method: .post,
            body: request,
            authorized: true
        )
        return try await APIService.shared.request(resource, useAuthen: true) // ✅ FIX
    }
}


// AuthRepositoryImpl.swift
extension AuthRepositoryImpl {
    func signInWithPassword(email: String, password: String) async throws -> SignInWithPasswordResponse {
        let request = SignInWithPasswordRequest(email: email, password: password)
        let resource = Resource<SignInWithPasswordResponse>(
            path: "auth/devices/login/password",
            method: .post,
            body: request,
            authorized: true
        )
        return try await APIService.shared.request(resource, useAuthen: true)
    }
}

extension AuthRepositoryImpl {

    func loginWithApple(
        request: AppleLoginRequest
    ) async throws -> AppleLoginResponse {

        let resource =
        Resource<AppleLoginResponse>(

            path: "auth/devices/login/apple/code",

            method: .post,

            body: request,

            authorized: true
        )

        return try await APIService.shared.request(
            resource,
            useAuthen: true
        )
    }
}
