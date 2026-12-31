package com.salect.salect.domain.usecase

import com.salect.salect.domain.common.AppResult
import com.salect.salect.domain.model.Terms
import com.salect.salect.domain.repository.AuthRepository

class SignUpUseCase(
    private val authRepository: AuthRepository
) {
    suspend operator fun invoke(signUpToken: String, agreedTerms: List<Terms>, name: String?): AppResult<Unit> =
        authRepository.signUp(signUpToken, agreedTerms, name)
}
