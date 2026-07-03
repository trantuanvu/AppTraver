



import SwiftUI
import Foundation
import UIKit
import Combine
import Security
import CryptoKit

@MainActor
class AuthChallengeViewModel: ObservableObject {

    private let authChallengeUseCase: AuthChallengeUseCase
    private let authDeviceRegisterUseCase: AuthDeviceRegisterUseCase

    @Published var challenge: String?
    @Published var signatureBase64: String = ""
    @Published var signatureHex: String = ""
    @Published var errorMessage: String?
    @Published var statusMessage: String = "Ready"
    @Published var publicPem: String = ""
    @Published var jwkJson: String = ""
    @Published var isLoading: Bool = false
    @Published var uuid: String = ""
    
    init() {
           let apiService = APIService.shared
           self.authChallengeUseCase = AuthChallengeUseCase(apiService: apiService)
           self.authDeviceRegisterUseCase = AuthDeviceRegisterUseCase(apiService: apiService)
       }
    

    // 1️⃣ Fetch challenge từ backend
    func fetchAuthChallenge() async throws -> String {
        let deviceId = DeviceUUIDManager.shared.uuid
        print("NEW DEVICE:",deviceId)
        self.uuid = deviceId
        guard !deviceId.isEmpty else {
            throw NSError(domain: "DeviceID", code: -1)
        }

        let response = try await authChallengeUseCase.getChallenge(for: deviceId)
        self.challenge = response.data.challenge
        return response.data.challenge
    }

    
    func signNonceFlow(_ nonce: String) async throws -> String {
        let tag = "com.mycompany.myapp.seckey.device1"
        let privKey = try createOrLoadSecureEnclaveKey(tag: tag)

        let messageData = Data(nonce.utf8)

        var error: Unmanaged<CFError>?
        guard let sig = SecKeyCreateSignature(
            privKey,
            .ecdsaSignatureMessageX962SHA256,
            messageData as CFData,
            &error
        ) as Data? else {
            throw (error?.takeRetainedValue() as Error?)
                ?? NSError(domain: "SigningError", code: -1)
        }

        return sig.base64EncodedString()
    }



    // MARK: - Secure Enclave helpers

    func createOrLoadSecureEnclaveKey(tag: String) throws -> SecKey {
        if let existing = privateKeyFromKeychain(tag: tag) {
            return existing
        }
        return try generateKeyInSecureEnclave(tag: tag)
    }

    func generateKeyInSecureEnclave(tag: String) throws -> SecKey {
        guard let access = SecAccessControlCreateWithFlags(
            nil,
            kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly,
            .privateKeyUsage,
            nil
        ) else {
            throw NSError(domain: "SecAccessControlError", code: -1)
        }

        let tagData = tag.data(using: .utf8)!

        let attributes: [String: Any] = [
            kSecAttrKeyType as String: kSecAttrKeyTypeECSECPrimeRandom,
            kSecAttrKeySizeInBits as String: 256,
            kSecAttrTokenID as String: kSecAttrTokenIDSecureEnclave,
            kSecPrivateKeyAttrs as String: [
                kSecAttrIsPermanent as String: true,
                kSecAttrApplicationTag as String: tagData,
                kSecAttrAccessControl as String: access
            ]
        ]

        var error: Unmanaged<CFError>?
        guard let key = SecKeyCreateRandomKey(attributes as CFDictionary, &error) else {
            throw error!.takeRetainedValue()
        }
        return key
    }

    func privateKeyFromKeychain(tag: String) -> SecKey? {
        let tagData = tag.data(using: .utf8)!

        let query: [String: Any] = [
            kSecClass as String: kSecClassKey,
            kSecAttrApplicationTag as String: tagData,
            kSecAttrKeyType as String: kSecAttrKeyTypeECSECPrimeRandom,
            kSecAttrKeyClass as String: kSecAttrKeyClassPrivate,
            kSecReturnRef as String: true,
            kSecMatchLimit as String: kSecMatchLimitOne
        ]

        var item: CFTypeRef?
        let status = SecItemCopyMatching(query as CFDictionary, &item)
        return status == errSecSuccess ? (item as! SecKey) : nil
    }
    
    // MARK: - Full flow (create key + export + send)
    func generateKeyFlow() async {
        do {
            await MainActor.run { statusMessage = "Creating key..." }
            let tag = "com.mycompany.myapp.seckey.device1"
            // 1) create or load private key in Secure Enclave
            let privKey = try createOrLoadSecureEnclaveKey(tag: tag)
            await MainActor.run { statusMessage = "Extracting public key..." }

            // 2) get public key SecKey
            guard let pubKey = SecKeyCopyPublicKey(privKey) else {
                await MainActor.run { statusMessage = "Failed to get public key" }
                return
            }

            // 3) raw external representation (ANSI X9.63 => 0x04 || X || Y)
            let rawPub = try externalRepresentationOfPublicKey(pubKey)

            guard rawPub.count == 65, rawPub.first == 0x04 else {
                await MainActor.run { statusMessage = "Unexpected public key format" }
                return
            }

            // 4) make PEM (SPKI) and JWK
            let pem = pemForP256PublicKey(rawPublicKey: rawPub)
            guard let jwk = jwkFromRawPublic(rawPub) else {
                await MainActor.run { statusMessage = "Failed to build JWK" }
                return
            }
            let jwkData = try JSONSerialization.data(withJSONObject: jwk, options: [.prettyPrinted])
            let jwkString = String(data: jwkData, encoding: .utf8) ?? ""

            // update UI
                self.publicPem = pem
                self.jwkJson = jwkString
                self.statusMessage = "Ready to send"
            
            print("PUBLIC KEY",publicPem)
            // 5) send to backend (example - optional, may fail if URL not configured)

        } catch {
            await MainActor.run {
                self.statusMessage = "Error: \(error.localizedDescription)"
            }
            print("Error in generateKeyFlow:", error)
        }
    }
    
    func externalRepresentationOfPublicKey(_ pubKey: SecKey) throws -> Data {
        var error: Unmanaged<CFError>?
        guard let data = SecKeyCopyExternalRepresentation(pubKey, &error) as Data? else {
            throw (error?.takeRetainedValue() as Error?) ?? NSError(domain: "SecKeyExternalError", code: -1, userInfo: nil)
        }
        return data
    }
    
    // MARK: - PEM/JWK helpers (reuse)
    func pemForP256PublicKey(rawPublicKey: Data) -> String {
        let spkiPrefixHex =
            "3059301306072A8648CE3D020106082A8648CE3D030107034200"

        guard let prefix = Data(hex: spkiPrefixHex) else {
            fatalError("Invalid SPKI prefix hex")
        }

        guard rawPublicKey.count == 65, rawPublicKey.first == 0x04 else {
            fatalError("Invalid uncompressed P-256 public key")
        }


        let spki = prefix + rawPublicKey
        return spki.base64EncodedString()
    }


    func jwkFromRawPublic(_ rawPublic: Data) -> [String: Any]? {
        guard rawPublic.count == 65, rawPublic[0] == 0x04 else { return nil }
        let x = rawPublic.subdata(in: 1..<33)
        let y = rawPublic.subdata(in: 33..<65)
        return [
            "kty": "EC",
            "crv": "P-256",
            "x": base64urlEncode(x),
            "y": base64urlEncode(y),
            "kid": "device-key-1"
        ]
    }
    
    func base64urlEncode(_ d: Data) -> String {
        var s = d.base64EncodedString()
        s = s.replacingOccurrences(of: "+", with: "-")
        s = s.replacingOccurrences(of: "/", with: "_")
        s = s.replacingOccurrences(of: "=", with: "")
        return s
    }
    
    
    func registerDevice() async throws {
        guard
           // let deviceId = UIDevice.current.identifierForVendor?.uuidString,
            !signatureBase64.isEmpty,
            !publicPem.isEmpty
        else {
            errorMessage = "Missing deviceId / signature / publicKey"
            return
        }
        let deviceId = DeviceUUIDManager.shared.uuid
        let request = AuthDeviceRegisterRequest(
            deviceId:  deviceId,
            deviceType: "Mobile",
            publicKey: publicPem,
            signature: signatureBase64,
            os: "IOS",
            osVersion: UIDevice.current.systemVersion,
            userAgent: "IOS"
        )

        do {
            let response = try await authDeviceRegisterUseCase.registerDevice(
                deviceId:  deviceId,
                request: request
            )

            print("ACCESS TOKEN:", response.data.access.accessToken)
            print("SESSION ID:", response.data.session.sessionId)
            // ✅ SAVE DEVICE SESSION
            try await DeviceSessionManager.shared.save(
                   deviceId:  deviceId,
                   sessionId: response.data.session.sessionId
               )
            
            // ✅ SAVE ACCESS TOKEN (CỰC KỲ QUAN TRỌNG)
            await TokenManager.shared.updateTokens(
                access: response.data.access.accessToken,
                refresh: nil
            )

            statusMessage = "Device registered"

        } catch {
            errorMessage = error.localizedDescription
            print("❌ REGISTER DEVICE FAILED:", error.localizedDescription)
            throw error   // ⬅️ CỰC KỲ QUAN TRỌNG

        }
    }
    
    @MainActor
    func runFirstInstallFlowIfNeeded() async {
        print("🚀 START DEVICE FLOW")
        isLoading = true
        defer {
            isLoading = false
            print("🏁 END DEVICE FLOW")
        }

//        await TokenManager.shared.clearTokens()
//        await DeviceSessionManager.shared.clear()
        
        do {
            print("🔑 STEP 1: Generate key")
            await generateKeyFlow()
            print("✅ Public key length:", publicPem.count)

            print("🌐 STEP 2: Fetch challenge")
            let nonce = try await fetchAuthChallenge()
            print("✅ Challenge:", nonce)

            print("✍️ STEP 3: Sign challenge")
           // try await signNonceFlow(nonce: nonce)
            signatureBase64 = try await signNonceFlow(nonce)

            print("📡 STEP 4: Register device")
            try await registerDevice()

            statusMessage = "Device ready ✅"
            print("🎉 DEVICE SETUP SUCCESS")

        }
//        catch {
//            errorMessage = error.localizedDescription
//            statusMessage = "Device setup failed ❌"
//            print("💥 DEVICE FLOW FAILED:", error)
//        }
        catch {
            print("💥 DEVICE FLOW FAILED:", error)

            if let apiError = error as? APIError {
                print("💥 APIError:", apiError)
                print("💥 Description:", apiError.localizedDescription)
            }

            print("💥 Full:", String(reflecting: error))
        }
    }

    @MainActor
    func runDeviceAuthFlowSession() async {
        isLoading = true
        defer { isLoading = false }

        do {
            print("🚀 START DEVICE AUTH FLOW NEW SESSION")

            // 1) Generate key + export public key (nếu chưa có)
            await generateKeyFlow()
            print("✅ Public key ready")

            // 2) Fetch challenge
//            let nonce = try await fetchAuthChallenge()
//            print("✅ Challenge:", nonce)
            let challengeResponse = try await authChallengeUseCase.getChallengeNew()
            let challenge = challengeResponse.data.challenge

            // 3) Sign challenge
          //  try await signNonceFlow(nonce: challenge)
            signatureBase64 = try await signNonceFlow(challenge)
            print("✍️ Challenge signed")

            // 4) Prepare deviceHash (ví dụ dùng publicPem hash)
            let deviceHash = SHA256.hash(data: Data(publicPem.utf8)).compactMap { String(format: "%02x", $0) }.joined()

            // 5) Call session API
            let sessionUseCase = AuthDeviceSessionUseCase(
                repository: AuthDeviceSessionRepository(apiService: APIService.shared)
            )

            try await sessionUseCase.execute(
                challenge: challenge,
                deviceHash: deviceHash,
                signature: signatureBase64
            )

            print("🎉 SESSION + TOKEN SAVED ✅")

        } catch {
            errorMessage = error.localizedDescription
            statusMessage = "Device auth failed ❌"
            print("💥 runDeviceAuthFlow error:", error)
        }
    }
    
    @MainActor
    func runDeviceAuthFlowSessionAffterLogout() async {
        isLoading = true
        defer { isLoading = false }

        do {
            print("🚀 START DEVICE AUTH FLOW NEW SESSION")

            // 1) Generate key + export public key (nếu chưa có)
            await generateKeyFlow()
            print("✅ Public key ready")

            // 2) Fetch challenge
//            let nonce = try await fetchAuthChallenge()
//            print("✅ Challenge:", nonce)
            let nonce = try await fetchAuthChallenge()
           // let challenge = challengeResponse.data.challenge

            // 3) Sign challenge
          //  try await signNonceFlow(nonce: challenge)
            signatureBase64 = try await signNonceFlow(nonce)
            print("✍️ Challenge signed")

            // 4) Prepare deviceHash (ví dụ dùng publicPem hash)
            let deviceHash = SHA256.hash(data: Data(publicPem.utf8)).compactMap { String(format: "%02x", $0) }.joined()

            // 5) Call session API
            let sessionUseCase = AuthDeviceSessionUseCase(
                repository: AuthDeviceSessionRepository(apiService: APIService.shared)
            )

            try await sessionUseCase.execute(
                challenge: nonce,
                deviceHash: deviceHash,
                signature: signatureBase64
            )
            
            print("🎉 SESSION + TOKEN SAVED ✅")

        } catch {
            errorMessage = error.localizedDescription
            statusMessage = "Device auth failed ❌"
            print("💥 runDeviceAuthFlow error:", error)
        }
    }

}


extension Data {
    init?(hex: String) {
        let len = hex.count / 2
        var data = Data(capacity: len)
        var index = hex.startIndex

        for _ in 0..<len {
            let nextIndex = hex.index(index, offsetBy: 2)
            let bytes = hex[index..<nextIndex]

            if let num = UInt8(bytes, radix: 16) {
                data.append(num)
            } else {
                return nil
            }
            index = nextIndex
        }
        self = data
    }
}


extension AuthChallengeViewModel {

    private var tokenUseCase: AuthDeviceTokenUseCase {
        AuthDeviceTokenUseCase(apiService: APIService.shared)
    }

    // 🔁 FULL FLOW: challenge mới → sign → refresh token
    @MainActor
    func runTokenRefreshFlow() async {
        isLoading = true
        defer { isLoading = false }

        do {
            // 1️⃣ Lấy challenge MỚI
            let challengeResponse = try await authChallengeUseCase.getChallengeNew()
            let challenge = challengeResponse.data.challenge
            print("🔐 New challenge:", challenge)

            // 2️⃣ Sign challenge (reuse Secure Enclave logic cũ)
          //  try await signNonceFlow(nonce: challenge)
            let signature = try await signNonceFlow(challenge)

            // 3️⃣ Prepare request
            guard let sessionId = await DeviceSessionManager.shared.getSessionId() else {
                throw APIError.custom("Missing sessionId")
            }

            let timestamp = Int64(Date().timeIntervalSince1970)

            let request = AuthDeviceTokenRefreshRequest(
                sessionId: sessionId,
                challenge: challenge,
                timestamp: timestamp,
                signature: signature
            )

            // 4️⃣ Call refresh token API
            let response = try await tokenUseCase.refreshToken(request: request)

            // 5️⃣ Save token
            await TokenManager.shared.updateTokens(
                access: response.data.accessToken,
                refresh: nil
            )

            statusMessage = "Token refreshed ✅"
            print("✅ AccessToken:", response.data.accessToken)

        } catch {
            errorMessage = error.localizedDescription
            statusMessage = "Token refresh failed ❌"
            print("💥 Token refresh error:", error)
        }
    }
    
    
}


extension AuthChallengeViewModel {

    /// ❗ DÙNG CHO APIService – KHÔNG ĐƯỢC ĐỤNG UI
    func refreshTokenSilently() async throws {

        // 1️⃣ Lấy challenge mới
        let challengeResponse = try await authChallengeUseCase.getChallengeNew()
        let challenge = challengeResponse.data.challenge
        print("🔐 [Silent] New challenge:", challenge)

        // 2️⃣ Sign challenge (Secure Enclave – reuse 100%)
        let signature = try await signNonceFlow(challenge)

        // 3️⃣ Prepare request
        guard let sessionId = await DeviceSessionManager.shared.getSessionId() else {
            throw APIError.custom("Missing sessionId")
        }

        let request = AuthDeviceTokenRefreshRequest(
            sessionId: sessionId,
            challenge: challenge,
            timestamp: Int64(Date().timeIntervalSince1970),
            signature: signature
        )

        // 4️⃣ Call refresh token API
        let response = try await tokenUseCase.refreshToken(request: request)

        // 5️⃣ Save token
        await TokenManager.shared.updateTokens(
            access: response.data.accessToken,
            refresh: nil
        )

        print("🔐 [Silent] Token refreshed OK")
    }
}
