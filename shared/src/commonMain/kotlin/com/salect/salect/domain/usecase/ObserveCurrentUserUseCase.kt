package com.salect.salect.domain.usecase

import com.salect.salect.domain.model.CurrentUser
import com.salect.salect.domain.repository.AuthRepository
import kotlinx.coroutines.flow.Flow

class ObserveCurrentUserUseCase(private val authRepository: AuthRepository) {
    operator fun invoke(): Flow<CurrentUser> = authRepository.observeCurrentUser()
}
