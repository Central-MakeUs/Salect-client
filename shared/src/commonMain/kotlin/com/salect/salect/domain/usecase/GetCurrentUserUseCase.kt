package com.salect.salect.domain.usecase

import com.salect.salect.domain.common.AppResult
import com.salect.salect.domain.model.CurrentUser
import com.salect.salect.domain.repository.AuthRepository
import kotlin.time.Instant

class GetCurrentUserUseCase(private val authRepository: AuthRepository) {
    suspend operator fun invoke(now: Instant): AppResult<CurrentUser> =
        authRepository.getCurrentUser(now)
}
