package com.salect.salect.domain.repository

import com.salect.salect.domain.common.AppResult
import com.salect.salect.domain.model.CurrentUser
import com.salect.salect.domain.model.SignInResult
import com.salect.salect.domain.model.SocialCredential
import com.salect.salect.domain.model.Terms
import kotlinx.coroutines.flow.Flow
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

    /** 서버를 부르지 않고 기기에 남은 로그인으로 판단한다. [now]에 로그인 기간이 끝났으면 토큰을 지운다. */
    suspend fun getCurrentUser(now: Instant): AppResult<CurrentUser>

    /** 지금 사용자부터 알리고, 로그인하거나 로그인이 끝날 때마다 이어서 알린다. */
    fun observeCurrentUser(): Flow<CurrentUser>
}
