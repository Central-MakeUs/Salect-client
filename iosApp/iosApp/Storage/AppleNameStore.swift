import Foundation

/// Apple이 처음 승인할 때 한 번만 주는 이름을 가입이 끝날 때까지 보관한다.
protocol AppleNameStore {
    /// 두 번째 로그인부터는 이름이 비어 오므로, 그때는 저장해 둔 이름을 그대로 둔다.
    func save(_ components: PersonNameComponents?, userId: String)

    /// 다른 Apple 계정의 이름이면 nil.
    func load(userId: String) -> String?

    func clear()
}
