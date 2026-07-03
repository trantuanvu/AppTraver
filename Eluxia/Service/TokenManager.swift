//
//  TokenManager.swift
//  Eluxia
//
//  Created by admin on 19/8/25.
//

import Foundation
import Security


actor TokenManager {
    static let shared = TokenManager()
    
    private let accessTokenKey = "ACCESS_TOKEN"
    private let refreshTokenKey = "REFRESH_TOKEN"
    private let oldPasswordKey = "OLD_PASSWORD"
    private let service = "myapp"
    
    // Lưu token
    func updateTokens(access: String?, refresh: String?,oldPassword: String? = nil) {
        if let access = access {
            KeychainHelper.standard.save(access, service: service, account: accessTokenKey)
        }
        if let refresh = refresh {
            KeychainHelper.standard.save(refresh, service: service, account: refreshTokenKey)
        }
        if let oldPassword = oldPassword {
                   KeychainHelper.standard.save(oldPassword, service: service, account: oldPasswordKey)
        }
    }
    
    // Lấy token
    func getAccessToken() -> String? {
        KeychainHelper.standard.read(service: service, account: accessTokenKey)
    }
    
    func getRefreshToken() -> String? {
        KeychainHelper.standard.read(service: service, account: refreshTokenKey)
    }
    
    func getOldPassword() -> String? {
            KeychainHelper.standard.read(service: service, account: oldPasswordKey)
    }
    
    
    // Xoá token (logout)
//    func clearTokens() {
//        KeychainHelper.standard.delete(service: service, account: accessTokenKey)
//   
//    }
    
    func clearTokens() {
        KeychainHelper.standard.delete(service: service, account: accessTokenKey)
        KeychainHelper.standard.delete(service: service, account: refreshTokenKey)
        KeychainHelper.standard.delete(service: service, account: oldPasswordKey)
    }
    
}


class KeychainHelper {
    static let standard = KeychainHelper()
    
    func save(_ data: String, service: String, account: String) {
        let data = Data(data.utf8)
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account,
            kSecValueData as String: data
        ]
        
        SecItemDelete(query as CFDictionary) // Xoá nếu tồn tại
        SecItemAdd(query as CFDictionary, nil)
    }
    
    func read(service: String, account: String) -> String? {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account,
            kSecReturnData as String: true,
            kSecMatchLimit as String: kSecMatchLimitOne
        ]
        
        var result: AnyObject?
        let status = SecItemCopyMatching(query as CFDictionary, &result)
        
        if status == errSecSuccess, let data = result as? Data {
            return String(data: data, encoding: .utf8)
        }
        return nil
    }
    
    func delete(service: String, account: String) {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account
        ]
        SecItemDelete(query as CFDictionary)
    }
}


