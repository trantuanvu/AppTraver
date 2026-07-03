//
//  DeleteAccountRepository.swift
//  KFly
//
//  Created by admin on 15/6/26.
//



import Foundation

protocol DeleteAccountRepository {

    func requestDeleteOtp()
    async throws -> DeleteAccountOtpResponse
    
    func verifyDeleteOtp(
          otpCode: String
      )
      async throws -> DeleteAccountOtpResponse
    
    func getDeletionReasons()
       async throws -> DeleteAccountReasonsResponse
    
    func submitDeletionSurvey(
        request: DeleteSurveyRequest
    ) async throws -> DeleteSurveyResponse
    
    func deleteAccount()
    async throws -> DeleteAccountResponse

}


struct DeleteAccountRepositoryImpl: DeleteAccountRepository {

    func requestDeleteOtp()
    async throws -> DeleteAccountOtpResponse {

        let resource =
        Resource<DeleteAccountOtpResponse>(

            path: "auth/user-portal/account/deletion/request",

            method: .post,

            body: Optional<String>.none,

            authorized: true
        )

        return try await APIService.shared.request(
            resource,
            useAuthen: true
        )
    }
    
    func verifyDeleteOtp(
        otpCode: String
    )
    async throws -> DeleteAccountOtpResponse {

        let body = VerifyDeleteOtpRequest(
            otpCode: otpCode
        )

        let resource =
        Resource<DeleteAccountOtpResponse>(

            path: "auth/user-portal/account/deletion/confirm",

            method: .post,

            body: body,

            authorized: true
        )

        return try await APIService.shared.request(
            resource,
            useAuthen: true
        )
    }
    
    func getDeletionReasons()
    async throws -> DeleteAccountReasonsResponse {

        let resource =
        Resource<DeleteAccountReasonsResponse>(

            path: "auth/user-portal/account/deletion-reasons",

            method: .get,

            body: Optional<String>.none,

            authorized: true
        )

        return try await APIService.shared.request(
            resource,
            useAuthen: true
        )
    }
    
    func submitDeletionSurvey(
        request: DeleteSurveyRequest
    ) async throws -> DeleteSurveyResponse {

        let resource =
        Resource<DeleteSurveyResponse>(

            path: "auth/user-portal/account/deletion-survey",

            method: .post,

            body: request,

            authorized: true
        )

        return try await APIService.shared.request(
            resource,
            useAuthen: true
        )
    }
    
    func deleteAccount()
    async throws -> DeleteAccountResponse {

        let resource =
        Resource<DeleteAccountResponse>(

            path: "auth/user-portal/account/deletion",

            method: .delete,

            body: Optional<String>.none,

            authorized: true
        )

        return try await APIService.shared.request(
            resource,
            useAuthen: true
        )
    }
    
}
