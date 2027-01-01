import Foundation
@testable import Salect

final class FakeAppleNameStore: AppleNameStore {
    private(set) var clearCount = 0

    func save(_ components: PersonNameComponents?, userId: String) {}

    func load(userId: String) -> String? { nil }

    func clear() { clearCount += 1 }
}
