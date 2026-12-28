import Foundation

enum SignInStrings {
    static let title = "담은 상품을 저장하려면\n가입이 필요해요"

    static let savedProducts = "방금 담은 상품"

    static let syncBenefit = "휴대폰을 바꿔도 위시리스트와 조합이 그대로 남아요"

    static let alertBenefit = "더 저렴한 조합이 생기면 바로 알려 드릴게요"

    static let startWithApple = "Apple로 시작하기"

    static let startWithKakao = "카카오로 시작하기"

    static let signInFailure = "로그인하지 못했어요. 잠시 후 다시 시도해 주세요."

    static let close = "닫기"

    static let loading = "로그인하는 중"

    static func count(_ count: Int) -> String { String(format: "%02d", count) }

    static func countLabel(_ count: Int) -> String { "\(count)개" }

    static func more(_ count: Int) -> String { "+\(count)" }
}
