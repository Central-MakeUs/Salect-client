import Shared

enum TermsStrings {
    static let title = "약관에 동의해 주세요"

    static let description = "필수 항목에 동의하면 상품을 저장할 수 있어요."

    static let agreeAll = "전체 동의"

    static let required = "[필수]"

    static let optional = "[선택]"

    static let agreeAndContinue = "동의하고 계속"

    static let back = "뒤로"

    static let loading = "약관을 불러오는 중"

    static let loadFailure = "약관을 불러오지 못했어요."

    static let loadUnavailable = "지금은 약관을 볼 수 없어요. 나중에 다시 가입해 주세요."

    static let retry = "다시 시도"

    static let signUpSuccess = "가입했어요."

    static let signUpFailure = "가입하지 못했어요. 다시 시도해 주세요."

    static let signUpRestart = "가입하지 못했어요. 다시 로그인해 주세요."

    static let signUpExpired = "가입 시간이 지났어요. 다시 로그인해 주세요."

    static func detail(_ title: String) -> String { "\(title) 보기" }

    static func restartMessage(_ error: AppError) -> String {
        error is AppErrorUnauthorized ? signUpExpired : signUpRestart
    }
}
