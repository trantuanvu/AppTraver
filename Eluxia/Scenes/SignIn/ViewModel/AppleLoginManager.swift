import AuthenticationServices
import UIKit

final class AppleLoginManager: NSObject, ObservableObject {
    var onLoginSuccess: ((AppleLoginPayload) -> Void)?
    var onLoginError: ((String) -> Void)?

    func startLogin() {
        let provider: ASAuthorizationAppleIDProvider = ASAuthorizationAppleIDProvider()
        let request: ASAuthorizationAppleIDRequest = provider.createRequest()
        request.requestedScopes = [.fullName, .email]

        let controller: ASAuthorizationController = ASAuthorizationController(authorizationRequests: [request])
        controller.delegate = self
        controller.presentationContextProvider = self
        controller.performRequests()
    }
}

extension AppleLoginManager: ASAuthorizationControllerDelegate {
    func authorizationController(
        controller: ASAuthorizationController,
        didCompleteWithAuthorization authorization: ASAuthorization
    ) {
        guard let credential = authorization.credential as? ASAuthorizationAppleIDCredential else {
            onLoginError?("Apple did not return a valid credential.")
            return
        }

        guard let authorizationCodeData = credential.authorizationCode,
              let authorizationCode = String(data: authorizationCodeData, encoding: .utf8) else {
            onLoginError?("Apple did not return an authorization code.")
            return
        }

        guard let identityTokenData = credential.identityToken,
              let identityToken = String(data: identityTokenData, encoding: .utf8) else {
            onLoginError?("Apple did not return an identity token.")
            return
        }

        let fullName: String = AppleLoginManager.formattedFullName(from: credential.fullName)
        let payload: AppleLoginPayload = AppleLoginPayload(
            accessToken: identityToken,
            scope: "name email",
            tokenType: "Bearer",
            idToken: identityToken,
            refreshToken: "",
            authorizationCode: authorizationCode,
            userId: credential.user,
            email: credential.email ?? "",
            fullName: fullName
        )

        onLoginSuccess?(payload)
    }

    func authorizationController(
        controller: ASAuthorizationController,
        didCompleteWithError error: Error
    ) {
        let authorizationError: ASAuthorizationError? = error as? ASAuthorizationError

        if authorizationError?.code == .canceled {
            onLoginError?("Apple sign in was cancelled.")
            return
        }

        onLoginError?(error.localizedDescription)
    }

    private static func formattedFullName(from components: PersonNameComponents?) -> String {
        guard let components else {
            return ""
        }

        let formatter: PersonNameComponentsFormatter = PersonNameComponentsFormatter()
        formatter.style = .default
        return formatter.string(from: components)
    }
}

extension AppleLoginManager: ASAuthorizationControllerPresentationContextProviding {
    func presentationAnchor(for controller: ASAuthorizationController) -> ASPresentationAnchor {
        let scenes: Set<UIScene> = UIApplication.shared.connectedScenes
        let windowScene: UIWindowScene? = scenes
            .compactMap { $0 as? UIWindowScene }
            .first { $0.activationState == .foregroundActive }
        let window: UIWindow? = windowScene?.windows.first { $0.isKeyWindow }

        guard let window else {
            onLoginError?("Unable to present Apple sign in because no active window was found.")
            return ASPresentationAnchor()
        }

        return window
    }
}
