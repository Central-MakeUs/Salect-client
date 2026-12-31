import Foundation
import Security

/// 키체인에 저장한 값 하나. 이 기기에만 두고 백업으로 옮기지 않는다.
struct KeychainItem {
    let account: String

    private var query: [CFString: Any] {
        [
            kSecClass: kSecClassGenericPassword,
            kSecAttrService: "com.salect.salect",
            kSecAttrAccount: account
        ]
    }

    private func check(_ status: OSStatus) throws {
        if status != errSecSuccess {
            throw NSError(domain: NSOSStatusErrorDomain, code: Int(status))
        }
    }

    func save(_ data: Data) throws {
        let values: [CFString: Any] = [
            kSecValueData: data,
            kSecAttrAccessible: kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly
        ]
        let status = SecItemUpdate(query as CFDictionary, values as CFDictionary)

        if status == errSecItemNotFound {
            try check(SecItemAdd(query.merging(values) { $1 } as CFDictionary, nil))
        } else {
            try check(status)
        }
    }

    /// 저장한 값이 없으면 nil.
    func load() throws -> Data? {
        var result: CFTypeRef?
        let status = SecItemCopyMatching(query.merging([kSecReturnData: true]) { $1 } as CFDictionary, &result)

        if status != errSecItemNotFound {
            try check(status)
        }
        return result as? Data
    }

    func remove() throws {
        let status = SecItemDelete(query as CFDictionary)

        if status != errSecItemNotFound {
            try check(status)
        }
    }
}
