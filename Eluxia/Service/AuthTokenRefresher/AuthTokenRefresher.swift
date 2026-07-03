//
//  AuthTokenRefresher.swift
//  Eluxia
//
//  Created by admin on 4/1/26.
//

import Foundation

actor AuthTokenRefresher {

    static let shared = AuthTokenRefresher()

    private let authChallengeUseCase =
        AuthChallengeUseCase(apiService: APIService.shared)

    private let tokenUseCase =
        AuthDeviceTokenUseCase(apiService: APIService.shared)

    func refreshToken() async throws {

        // 1️⃣ Challenge mới
        let challengeResponse = try await authChallengeUseCase.getChallengeNew()
        let challenge = challengeResponse.data.challenge

        // 2️⃣ Sign (reuse Secure Enclave – OK)
        let signature = try await SecureEnclaveSigner.shared.sign(challenge)

        // 3️⃣ Session
        guard let sessionId = await DeviceSessionManager.shared.getSessionId() else {
            throw APIError.custom("Missing sessionId")
        }

        let request = AuthDeviceTokenRefreshRequest(
            sessionId: sessionId,
            challenge: challenge,
            timestamp: Int64(Date().timeIntervalSince1970),
            signature: signature
        )

        // 4️⃣ Refresh
        let response = try await tokenUseCase.refreshToken(request: request)

        // 5️⃣ SAVE TOKEN (await xong mới return)
        await TokenManager.shared.updateTokens(
            access: response.data.accessToken,
            refresh: nil
        )

        print("🔐 Token refreshed & saved")
    }
}

actor SecureEnclaveSigner {

    static let shared = SecureEnclaveSigner()

    func sign(_ nonce: String) async throws -> String {
        let tag = "com.mycompany.myapp.seckey.device1"
        let privKey = try createOrLoadSecureEnclaveKey(tag: tag)

        let data = Data(nonce.utf8)

        var error: Unmanaged<CFError>?
        guard let sig = SecKeyCreateSignature(
            privKey,
            .ecdsaSignatureMessageX962SHA256,
            data as CFData,
            &error
        ) as Data? else {
            throw error!.takeRetainedValue()
        }

        return sig.base64EncodedString()
    }

    // reuse toàn bộ Secure Enclave helpers của bạn
}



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


