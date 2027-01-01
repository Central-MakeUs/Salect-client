package com.salect.salect.domain.repository

import com.salect.salect.domain.common.AppResult
import com.salect.salect.domain.model.SignInResult
import com.salect.salect.domain.model.SocialCredential
import com.salect.salect.domain.model.Terms
import kotlin.time.Instant

interface AuthRepository {
    /** 기존 회원이면 토큰을 보안 저장소에 저장한 뒤 [SignInResult.SignedIn]을 돌려준다. */
    suspend fun signIn(credential: SocialCredential): AppResult<SignInResult>

    /** 약관에 동의해 가입하고 바로 로그인한다. [name]은 소셜 계정이 이름을 준 때만 넣는다. */
    suspend fun signUp(signUpToken: String, agreedTerms: List<Terms>, name: String?): AppResult<Unit>

    /**
     * 저장된 로그인을 이어 쓸 수 있으면 true. 액세스 토큰이 만료됐으면 [now] 기준으로 판단해 새로 받는다.
     * 다시 로그인해야 하면 토큰을 지우고 false, 연결 문제로 확인하지 못하면 토큰을 둔 채 실패를 돌려준다.
     */
    suspend fun restoreSession(now: Instant): AppResult<Boolean>
}
