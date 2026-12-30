import Foundation
import os

/// Apple이 처음 승인할 때 한 번만 주는 이름. 가입 요청에 넣을 때까지 잃지 않도록 키체인에 둔다.
struct KeychainAppleNameStore {
    private static let logger = Logger(subsystem: "com.salect.salect", category: "KeychainAppleNameStore")

    private let item = KeychainItem(account: "appleName")

    /// 두 번째 로그인부터는 이름이 비어 오므로, 그때는 저장해 둔 이름을 그대로 둔다.
    func save(_ components: PersonNameComponents?) {
        let name = components.map { PersonNameComponentsFormatter().string(from: $0) } ?? ""

        if !name.isEmpty {
            do {
                try item.save(Data(name.utf8))
            } catch {
                Self.logger.error("Apple 이름 저장 실패: \(error, privacy: .private)")
            }
        }
    }
}
