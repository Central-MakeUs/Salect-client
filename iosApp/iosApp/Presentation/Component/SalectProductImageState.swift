import UIKit

enum SalectProductImageState {
    /// 받는 중이거나 아직 준비되지 않은 사진. 스켈레톤을 보여 준다.
    case loading

    case loaded(UIImage)

    /// 받지 못했거나 사진이 없다고 확정된 상품. 상품 기본 이미지를 보여 준다.
    case unavailable
}
