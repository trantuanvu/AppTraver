//
//  DeleteAccountViewModel.swift
//  KFly
//
//  Created by admin on 15/6/26.
//



import Foundation

enum DeleteAction {

    case none

    case requestOtp

    case verifyOtp

    case deleteAccount
    
    case loadReasons
    
    case submitSurvey
    

}

@MainActor
final class DeleteAccountViewModel: ObservableObject {

    @Published var state: AuthState = .idle
    @Published var currentAction: DeleteAction = .none
    @Published var isRequestingOtp = false
    @Published var isVerifyingOtp = false
    @Published var isDeletionReasons = false
    @Published var isSubmitDeletionSurvey = false
    @Published var isDeleteAccount = false
    @Published var deletionReasons: [DeleteReasonItem] = []
    @Published var selectedReason: DeleteReasonItem?
    @Published var customReason: String = ""
    

    private let requestDeleteOtpUseCase =
    RequestDeleteOtpUseCase()
    private let verifyDeleteOtpUseCase =
    VerifyDeleteOtpUseCase()
    private let getDeletionReasonsUseCase =
    GetDeletionReasonsUseCase()
    private let submitDeletionSurveyUseCase =
    SubmitDeletionSurveyUseCase()
    private let deleteAccountUseCase =
    DeleteAccountUseCase()

}

extension DeleteAccountViewModel {

    func requestDeleteOtp() {

        Task {

            isRequestingOtp = true

            state = .loading

            currentAction = .requestOtp

            do {

                let response =
                try await requestDeleteOtpUseCase.execute()

                if response.success {

                    state = .success

                } else {

                    state = .error(
                        response.localizedMessage
                        ?? response.message
                        ?? "Request OTP failed"
                    )
                }

            }
            catch let error as APIError {

                let message = mapAPIError(error)

                    print("🔥 DELETE OTP ERROR:", message)

                    state = .error(message)
            }
            catch {

                state = .error(
                    "Network error"
                )
            }

            isRequestingOtp = false
        }
    }
    
    func verifyDeleteOtp(
        otpCode: String
    ) {

        Task {

            isVerifyingOtp = true

            state = .loading

            currentAction = .verifyOtp

            do {

                let response =
                try await verifyDeleteOtpUseCase.execute(
                    otpCode: otpCode
                )

                if response.success {

                    state = .success

                } else {

                    state = .error(
                        response.localizedMessage
                        ?? response.message
                        ?? "Verify OTP failed"
                    )
                }

            }
            catch let error as APIError {

                let message =
                mapAPIError(error)

                print(
                    "🔥 VERIFY DELETE OTP ERROR:",
                    message
                )

                state = .error(message)

            }
            catch {

                state = .error(
                    "Network error"
                )
            }

            isVerifyingOtp = false
        }
    }
    
    func loadDeletionReasons() {

        Task {

            isDeletionReasons = true

            state = .loading

            currentAction = .loadReasons

            do {

                let response =
                try await getDeletionReasonsUseCase.execute()

                if response.success {

                    deletionReasons =
                    response.data.sorted {
                        ($0.sortOrder ?? 0)
                        <
                        ($1.sortOrder ?? 0)
                    }

                    state = .success

                } else {

                    state = .error(
                        response.localizedMessage
                        ?? response.message
                        ?? "Load reasons failed"
                    )
                }

            }
            catch let error as APIError {

                let message =
                mapAPIError(error)

                print(
                    "🔥 LOAD DELETE REASONS ERROR:",
                    message
                )

                state = .error(message)
            }
            catch {

                state = .error(
                    "Network error"
                )
            }

            isDeletionReasons = false
        }
    }
    
    func submitDeletionSurvey() {

        Task {

            isSubmitDeletionSurvey = true

            state = .loading

            currentAction = .submitSurvey

            do {

                let reasonText: String

                if !customReason
                    .trimmingCharacters(
                        in: .whitespacesAndNewlines
                    )
                    .isEmpty {

                    reasonText = customReason

                } else {

                    reasonText =
                    selectedReason?.label ?? ""
                }

                let request =
                DeleteSurveyRequest(
                    customReason: reasonText
                )

                let response =
                try await submitDeletionSurveyUseCase
                    .execute(
                        request: request
                    )

                if response.success {

                    state = .success

                } else {

                    state = .error(
                        response.localizedMessage
                        ?? response.message
                        ?? "Submit survey failed"
                    )
                }

            }
            catch let error as APIError {

                let message =
                mapAPIError(error)

                print(
                    "🔥 SUBMIT SURVEY ERROR:",
                    message
                )

                state = .error(message)
            }
            catch {

                state = .error(
                    "Network error"
                )
            }

            isSubmitDeletionSurvey = false
        }
    }
    
    func deleteAccount() {

        Task {

            isDeleteAccount = true

            state = .loading

            currentAction = .deleteAccount

            do {

                let response =
                try await deleteAccountUseCase.execute()

                if response.success {

                    state = .success

                } else {

                    state = .error(
                        response.localizedMessage
                        ?? response.message
                        ?? "Delete account failed"
                    )
                }

            }
            catch let error as APIError {

                let message =
                mapAPIError(error)

                print(
                    "🔥 DELETE ACCOUNT ERROR:",
                    message
                )

                state = .error(message)
            }
            catch {

                state = .error(
                    "Network error"
                )
            }

            isDeleteAccount = false
        }
    }
    
    
    private func mapAPIError(
        _ error: APIError
    ) -> String {

        switch error {

        case .api(let dto):

            if let localizedMessage =
                dto.localizedMessage,
               !localizedMessage.isEmpty {

                return localizedMessage
            }

            if let first =
                dto.errors?.first {

                return first.localizedMessage
                ?? first.message
                ?? "Unknown error"
            }

            return dto.message ?? "Unknown error"

        case .custom(let message):
            return message

        case .unauthorized:
            return "Unauthorized"

        case .notFound:
            return "Resource not found"

        case .serverError:
            return "Server error"

        case .decodingError:
            return "Data processing error"
        }
    }
    
}
