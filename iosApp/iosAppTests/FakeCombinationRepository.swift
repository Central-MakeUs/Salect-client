import Shared

/// 정해 둔 조합을 돌려준다. 처음에는 저장한 조합이 없다.
final class FakeCombinationRepository: CombinationRepository {
    var result: any AppResult = AppResultSuccess<NSArray>(data: [])

    static func saved(itemIds: [Int64]) -> any AppResult {
        let combination = SavedCombination(
            id: 1,
            kind: .maxDiscount,
            wishlistItemIds: itemIds.map { KotlinLong(value: $0) }
        )

        return AppResultSuccess<NSArray>(data: [combination])
    }

    func getSavedCombinations() async throws -> any AppResult {
        result
    }
}
