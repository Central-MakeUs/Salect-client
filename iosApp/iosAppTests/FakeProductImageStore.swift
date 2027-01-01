import Shared
import UIKit
@testable import Salect

final class FakeProductImageStore: ProductImageStore {
    var images: [Int64: UIImage] = [:]

    private(set) var removedIds: [Int64] = []

    func save(_ image: UIImage, itemId: Int64) async -> any AppResult {
        images[itemId] = image
        return AppResultSuccess<NSNull>(data: NSNull())
    }

    func load(itemId: Int64) async -> UIImage? {
        images[itemId]
    }

    func remove(itemIds: [Int64]) async {
        removedIds += itemIds
    }
}
