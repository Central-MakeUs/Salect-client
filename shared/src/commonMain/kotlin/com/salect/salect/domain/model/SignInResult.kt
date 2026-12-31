package com.salect.salect.domain.model

sealed interface SignInResult {
    data object SignedIn : SignInResult

    /** 가입하지 않은 계정. [signUpToken]은 약관에 동의한 뒤 가입을 요청할 때 쓴다. */
    data class SignUpRequired(val signUpToken: String) : SignInResult
}
