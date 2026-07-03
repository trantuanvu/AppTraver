//
//  DeviceSessionManager.swift
//  Eluxia
//
//  Created by admin on 17/12/25.
//

import Foundation

import Foundation
import Security

actor DeviceSessionManager {

    static let shared = DeviceSessionManager()

    private let service = "com.eluxia.device.session"

    private enum Key: String {
      //  case deviceId = "device_id"
        case sessionId = "session_id"
    }

    // MARK: - Save

    func save(deviceId: String, sessionId: String) throws {
       // try save(value: deviceId, for: .deviceId)
        try save(value: sessionId, for: .sessionId)
    }

    // MARK: - Get


    func getSessionId() -> String? {
        getValue(for: .sessionId)
    }

    // MARK: - Clear

    func clear() {
     //   delete(.deviceId)
        print("DELETE SESSION 1:")
        delete(.sessionId)
    }
    func clearSessionOnly() async {
        print("DELETE SESSION 2:")
       delete(.sessionId)
          // ❌ KHÔNG delete deviceId
      }

    // MARK: - Keychain helpers

    private func save(value: String, for key: Key) throws {
        let data = value.data(using: .utf8)!

        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: key.rawValue
        ]

        SecItemDelete(query as CFDictionary)

        let item: [String: Any] = query.merging([
            kSecValueData as String: data
        ]) { $1 }

        let status = SecItemAdd(item as CFDictionary, nil)
        guard status == errSecSuccess else {
            throw NSError(domain: "KeychainError", code: Int(status))
        }
    }

    private func getValue(for key: Key) -> String? {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: key.rawValue,
            kSecReturnData as String: true,
            kSecMatchLimit as String: kSecMatchLimitOne
        ]

        var item: CFTypeRef?
        let status = SecItemCopyMatching(query as CFDictionary, &item)

        guard
            status == errSecSuccess,
            let data = item as? Data
        else { return nil }

        return String(data: data, encoding: .utf8)
    }

    private func delete(_ key: Key) {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: key.rawValue
        ]
        SecItemDelete(query as CFDictionary)
    }
}
