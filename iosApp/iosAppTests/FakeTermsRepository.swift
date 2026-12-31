import Shared

/// 정해 둔 결과를 부를 때마다 차례로 돌려준다.
final class FakeTermsRepository: TermsRepository {
    private var results: [any AppResult]

    func getTerms() async throws -> any AppResult { results.removeFirst() }

    init(results: [any AppResult]) {
        self.results = results
    }
}
