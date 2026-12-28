/// 간편 가입 화면에 보여 줄 방금 담은 상품. 사진은 받는 동안 `.loading`으로 둔다.
struct SignInProduct: Identifiable {
    let id: String

    let imageState: SalectProductImageState
}
