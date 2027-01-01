import Shared
import UIKit

/// 캡처에서 잘라 낸 상품 사진을 기기에만 둔다. 서버는 사진을 받지도 주지도 않는다.
protocol ProductImageStore {
    /// 담기 응답에서 받은 위시리스트 상품의 id로 저장한다.
    func save(_ image: UIImage, itemId: Int64) async -> any AppResult

    /// 저장한 사진이 없으면 nil
    func load(itemId: Int64) async -> UIImage?

    func remove(itemIds: [Int64]) async
}
