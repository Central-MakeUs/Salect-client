import Shared

/// 정해 둔 결과를 돌려주고 받은 요청을 기억한다.
final class FakeWishlistRepository: WishlistRepository {
    var itemsResult: any AppResult

    var pinResult: any AppResult = AppResultFailure(error: AppErrorNetworkError(cause: nil))

    var deleteResult: any AppResult = AppResultSuccess<NSNull>(data: NSNull())

    private(set) var pinRequests: [Bool] = []

    private(set) var deletedIds: [[Int64]] = []

    func getItems() async throws -> any AppResult {
        itemsResult
    }

    func updatePin(id: Int64, isPinned: Bool) async throws -> any AppResult {
        pinRequests.append(isPinned)
        return pinResult
    }

    func deleteItems(ids: [KotlinLong]) async throws -> any AppResult {
        deletedIds.append(ids.map(\.int64Value).sorted())
        return deleteResult
    }

    init(itemsResult: any AppResult) {
        self.itemsResult = itemsResult
    }
}
