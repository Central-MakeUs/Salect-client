package com.salect.salect.di

import com.salect.salect.data.local.AccessTokenProvider
import com.salect.salect.data.local.AuthTokenStore
import com.salect.salect.data.remote.ApiClientFactory
import com.salect.salect.data.remote.AuthRemoteDataSource
import com.salect.salect.data.remote.TermsRemoteDataSource
import com.salect.salect.data.remote.WishlistRemoteDataSource
import com.salect.salect.data.repository.AuthRepositoryImpl
import com.salect.salect.data.repository.TermsRepositoryImpl
import com.salect.salect.data.repository.WishlistRepositoryImpl
import com.salect.salect.domain.repository.AuthRepository
import com.salect.salect.domain.repository.TermsRepository
import com.salect.salect.domain.repository.WishlistRepository
import kotlin.time.Clock

/** 플랫폼 구현을 받아 `data` 구현을 조립한다. HTTP 클라이언트 타입을 밖으로 내보내지 않는다. */
class SharedContainer(
    apiHost: String,
    authTokenStore: AuthTokenStore
) {
    private val apiClient = ApiClientFactory(apiHost).create()

    val authRepository: AuthRepository = AuthRepositoryImpl(
        remoteDataSource = AuthRemoteDataSource(apiClient),
        tokenStore = authTokenStore
    )

    val wishlistRepository: WishlistRepository = WishlistRepositoryImpl(
        remoteDataSource = WishlistRemoteDataSource(apiClient),
        accessTokenProvider = AccessTokenProvider(authRepository, authTokenStore, Clock.System)
    )

    val termsRepository: TermsRepository = TermsRepositoryImpl(TermsRemoteDataSource(apiClient))
}
