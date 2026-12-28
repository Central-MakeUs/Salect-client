import UIKit

/// 간편 가입 화면에 보여 줄 방금 담은 상품. 사진이 없으면 상품 기본 이미지를 쓴다.
struct SignInProduct: Identifiable {
    let id: String

    let image: UIImage?
}
