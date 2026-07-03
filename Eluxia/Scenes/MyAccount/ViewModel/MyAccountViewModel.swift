

import Foundation

@MainActor
final class MyAccountViewModel: ObservableObject {

    @Published var isLoggingOut = false
    @Published var errorMessage: String?

    private let logoutUseCase = LogoutDeviceUseCase()
    // 🔧 FIX: inject AuthChallengeViewModel để gọi lại session
    private let authVM = AuthChallengeViewModel()
    private let getProfileUseCase = GetProfileUseCase()
    private let disconnectAppleUseCase = DisconnectAppleUseCase()
    
    @Published var isDisconnectingApple = false
    
    @Published var title = ""

    @Published var firstName = ""

    @Published var lastName = ""

    @Published var email = ""

    @Published var areaCode = "+84"

    @Published var phoneNumber = ""

    @Published var country = ""

    @Published var hasPassword = false

    @Published var hasAppleConnect = false

    @Published var isLoadingProfile = false

    func logout(
        onSuccess: @escaping () -> Void
    ) {
        isLoggingOut = true
        errorMessage = nil

        Task {
            do {
                try await logoutUseCase.execute()
                // 🔧 FIX 1️⃣: gọi lại device auth flow để lấy session + token mới
                await authVM.runDeviceAuthFlowSessionAffterLogout()
                // 🔥 ĐẢM BẢO token tồn tại
                guard await TokenManager.shared.getAccessToken() != nil else {
                    throw APIError.custom("Token not ready")
                }

                print("🔐 New session + token injected")
                onSuccess()
            } catch {
                errorMessage = error.localizedDescription
                print("❌ Logout failed:", error)
            }
            isLoggingOut = false
        }
    }
    
    func loadProfile() {

        isLoadingProfile = true

        Task {

            defer {
                isLoadingProfile = false
            }

            do {

                let response =
                try await getProfileUseCase.execute()

                guard let profile = response.data else {
                    return
                }

                title = profile.title ?? ""

                firstName = profile.firstName ?? ""

                lastName = profile.lastName ?? ""

                email = profile.email ?? ""

                areaCode =
                profile.areaCode ?? "+84"

                phoneNumber =
                profile.phoneNumber ?? ""

                country =
                profile.defaultCountry ?? ""

                hasPassword =
                profile.hasPassword

                hasAppleConnect =
                profile.hasAppleConnect

            } catch {

                errorMessage =
                error.localizedDescription

                print(
                    "❌ Load Profile Failed:",
                    error
                )
            }
        }
    }
    
    func disconnectApple() {

        isDisconnectingApple = true

        Task {

            defer {
                isDisconnectingApple = false
            }

            do {

                try await disconnectAppleUseCase.execute()

                hasAppleConnect = false

                print("✅ Apple disconnected")

            } catch {

                errorMessage =
                error.localizedDescription

                print(
                    "❌ Disconnect Apple Failed:",
                    error
                )
            }
        }
    }
    
}
