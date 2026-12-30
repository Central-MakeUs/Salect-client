/// 소셜 로그인을 마친 신규 회원이 가입할 때 쓰는 값. 약관 동의 화면으로 넘긴다.
struct SignUpTicket: Hashable {
    /// 서버가 준 가입용 토큰. 30분 동안 쓸 수 있다.
    let token: String

    /// 소셜 계정이 이름을 준 때만 있다.
    let name: String?
}
