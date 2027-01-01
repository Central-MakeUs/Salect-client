package com.salect.salect.data.local

import com.salect.salect.domain.common.AppResult
import com.salect.salect.domain.model.CurrentUser
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow

/** 토큰을 [tokenStore]에 두고, 토큰이 생기거나 지워질 때마다 [currentUser]로 알린다. */
internal class AuthSessionStore(private val tokenStore: AuthTokenStore) : AuthTokenStore {
    private val _currentUser = MutableStateFlow(readCurrentUser())
    val currentUser: StateFlow<CurrentUser> = _currentUser.asStateFlow()

    private fun readCurrentUser(): CurrentUser {
        val stored = tokenStore.load()

        return if (stored is AppResult.Success && stored.data != null) CurrentUser.MEMBER else CurrentUser.GUEST
    }

    private fun updateOnSuccess(result: AppResult<*>, user: CurrentUser): AppResult<*> {
        if (result is AppResult.Success) {
            _currentUser.value = user
        }
        return result
    }

    override fun save(tokens: AuthTokens): AppResult<*> =
        updateOnSuccess(tokenStore.save(tokens), CurrentUser.MEMBER)

    override fun load(): AppResult<AuthTokens?> = tokenStore.load()

    override fun clear(): AppResult<*> = updateOnSuccess(tokenStore.clear(), CurrentUser.GUEST)
}
