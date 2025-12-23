//
//  KeychainTokenStore.swift
//  OrientationApp
//
//  Created by Erik Lihhats on 21.12.2025.
//

import Foundation
import Security

// TODO: LATER EXPLORE IN DETAILS
final class KeychainTokenStore: ITokenStore {
    private let service: String
    private let account: String
    
    init (
        service: String = Bundle.main.bundleIdentifier!,
        account: String = "sportmap.jwt"
    ) {
        self.service = service
        self.account = account
    }
    
    func readToken() -> String? {
        var query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account,
            kSecMatchLimit as String: kSecMatchLimitOne,
            kSecReturnData as String: true,
        ]
        var item: CFTypeRef?
        let status = SecItemCopyMatching(query as CFDictionary, &item)
        guard status == errSecSuccess, let data = item as? Data else {
            return nil
        }
        return String(data: data, encoding: .utf8)
    }
    
    func saveToken(_ token: String) throws {
        let data = Data(token.utf8)
        
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
                        kSecAttrService as String: service,
                        kSecAttrAccount as String: account
        ]
        
        let attributes: [String: Any] = [
            kSecValueData as String: data
        ]
        
        let updateStatus = SecItemUpdate(query as CFDictionary, attributes as CFDictionary)
        if updateStatus == errSecSuccess {
            return
        }
        
        var addQuery = query
        addQuery[kSecValueData as String] = data
        let addStatus = SecItemAdd(addQuery as CFDictionary, nil)
        
        if addStatus != errSecSuccess {
            throw APIError.requestFailed(message: keychainErrorMessage(addStatus))
        }
    }
    
    func deleteToken() throws {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account
        ]

        let status = SecItemDelete(query as CFDictionary)
        if status == errSecSuccess || status == errSecItemNotFound {
            return
        }
        throw APIError.requestFailed(message: keychainErrorMessage(status))
    }
    
    private func keychainErrorMessage(_ status: OSStatus) -> String {
        let defaultMsg = "Keychain error (status \(status))"
        guard let msg = SecCopyErrorMessageString(status, nil) as String? else {
            return defaultMsg
        }
        return "\(defaultMsg): \(msg)"
    }
}
