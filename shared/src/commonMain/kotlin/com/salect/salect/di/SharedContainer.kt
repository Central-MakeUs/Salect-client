package com.salect.salect.di

import com.salect.salect.data.local.AccessTokenProvider
import com.salect.salect.data.local.AuthSessionStore
import com.salect.salect.data.local.AuthTokenStore
import com.salect.salect.data.remote.ApiClientFactory
import com.salect.salect.data.remote.AuthRemoteDataSource
import com.salect.salect.data.remote.AuthorizedRequester
import com.salect.salect.data.remote.CombinationRemoteDataSource
import com.salect.salect.data.remote.TermsRemoteDataSource
import com.salect.salect.data.remote.WishlistRemoteDataSource
import com.salect.salect.data.repository.AuthRepositoryImpl
import com.salect.salect.data.repository.CombinationRepositoryImpl
import com.salect.salect.data.repository.TermsRepositoryImpl
import com.salect.salect.data.repository.WishlistRepositoryImpl
import com.salect.salect.domain.repository.AuthRepository
import com.salect.salect.domain.repository.CombinationRepository
import com.salect.salect.domain.repository.TermsRepository
import com.salect.salect.domain.repository.WishlistRepository
import kotlin.time.Clock

/** 플랫폼 구현을 받아 `data` 구현을 조립한다. HTTP 클라이언트 타입을 밖으로 내보내지 않는다. */
class SharedContainer(
    apiHost: String,
    authTokenStore: AuthTokenStore
) {
    private val apiClient = ApiClientFactory(apiHost).create()

    private val sessionStore = AuthSessionStore(authTokenStore)

    val authRepository: AuthRepository = AuthRepositoryImpl(
        remoteDataSource = AuthRemoteDataSource(apiClient),
        sessionStore = sessionStore
    )

    /** 재발급을 한 번만 하도록 로그인이 필요한 저장소가 함께 쓴다. */
    private val authorizedRequester = AuthorizedRequester(
        AccessTokenProvider(authRepository, sessionStore, Clock.System)
    )

    val wishlistRepository: WishlistRepository = WishlistRepositoryImpl(
        remoteDataSource = WishlistRemoteDataSource(apiClient),
        authorizedRequester = authorizedRequester
    )

    val combinationRepository: CombinationRepository = CombinationRepositoryImpl(
        remoteDataSource = CombinationRemoteDataSource(apiClient),
        authorizedRequester = authorizedRequester
    )

    val termsRepository: TermsRepository = TermsRepositoryImpl(TermsRemoteDataSource(apiClient))
}
