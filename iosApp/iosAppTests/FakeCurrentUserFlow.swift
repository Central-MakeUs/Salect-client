import Shared

/// 회원으로 시작해 보낸 사용자를 차례로 알린다.
final class FakeCurrentUserFlow: Kotlinx_coroutines_coreFlow {
    private let stream: AsyncStream<CurrentUser>

    private let continuation: AsyncStream<CurrentUser>.Continuation

    private(set) var isObserved = false

    func send(_ user: CurrentUser) {
        continuation.yield(user)
    }

    func collect(collector: any Kotlinx_coroutines_coreFlowCollector) async throws {
        try await collector.emit(value: CurrentUser.member)
        isObserved = true
        for await user in stream {
            try await collector.emit(value: user)
        }
    }

    init() {
        var saved: AsyncStream<CurrentUser>.Continuation!

        stream = AsyncStream { saved = $0 }
        continuation = saved
    }
}
