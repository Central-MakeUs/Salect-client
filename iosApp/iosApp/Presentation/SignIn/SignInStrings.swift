import Foundation
import Shared

enum SignInStrings {
    static let title = "담은 상품을 저장하려면\n가입이 필요해요"

    static let savedProducts = "방금 담은 상품"

    static let syncBenefit = "휴대폰을 바꿔도 위시리스트와 조합이 그대로 남아요"

    static let alertBenefit = "더 저렴한 조합이 생기면 바로 알려 드릴게요"

    static let startWithApple = "Apple로 시작하기"

    static let startWithKakao = "카카오로 시작하기"

    static let signInFailure = "로그인하지 못했어요."

    static let signInRetryableFailure = "로그인하지 못했어요. 다시 시도해 주세요."

    static let connectionFailure = "연결이 원활하지 않아요. 잠시 후 다시 시도해 주세요."

    static let signUpRequired = "아직 가입하지 않은 계정이에요."

    static let signInSuccess = "로그인했어요."

    // MARK: - 기존 계정 로그인

    static let existingAccountTitle = "기존 계정으로 로그인"

    static let existingAccountDescription = "가입하신 계정으로 계속 이용해 주세요."

    static let signInWithApple = "Apple로 로그인"

    static let signInWithKakao = "카카오로 로그인"

    // MARK: - 공통

    static let close = "닫기"

    static let loading = "로그인하는 중"

    static func failure(_ error: AppError) -> String {
        if error is AppErrorNetworkError {
            return connectionFailure
        } else {
            return error.isRetryable ? signInRetryableFailure : signInFailure
        }
    }

    static func count(_ count: Int) -> String { String(format: "%02d", count) }

    static func countLabel(_ count: Int) -> String { "\(count)개" }

    static func more(_ count: Int) -> String { "+\(count)" }
}
