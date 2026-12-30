import Foundation
import os

struct KeychainAppleNameStore: AppleNameStore {
    private struct StoredName: Codable {
        let userId: String

        let name: String
    }

    private static let logger = Logger(subsystem: "com.salect.salect", category: "KeychainAppleNameStore")

    private let item: KeychainItem

    /// 이름은 가입의 선택 값이라, 실패해도 기록만 하고 이어 간다.
    @discardableResult
    private func perform<T>(_ name: StaticString, _ action: () throws -> T?) -> T? {
        do {
            return try action()
        } catch {
            Self.logger.error("Apple 이름 \(name, privacy: .public) 실패: \(error, privacy: .private)")
            return nil
        }
    }

    func save(_ components: PersonNameComponents?, userId: String) {
        let name = components.map { PersonNameComponentsFormatter().string(from: $0) } ?? ""

        if !name.isEmpty {
            perform("save") { try item.save(JSONEncoder().encode(StoredName(userId: userId, name: name))) }
        }
    }

    func load(userId: String) -> String? {
        let stored = perform("load") {
            try item.load().map { try JSONDecoder().decode(StoredName.self, from: $0) }
        }

        return stored?.userId == userId ? stored?.name : nil
    }

    func clear() {
        perform("clear") { try item.remove() }
    }

    init(account: String = "appleName") {
        item = KeychainItem(account: account)
    }
}
