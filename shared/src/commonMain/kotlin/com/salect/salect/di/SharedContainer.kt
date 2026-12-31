package com.salect.salect.di

import com.salect.salect.data.local.AuthTokenStore
import com.salect.salect.data.remote.ApiClientFactory
import com.salect.salect.data.remote.AuthRemoteDataSource
import com.salect.salect.data.repository.AuthRepositoryImpl
import com.salect.salect.domain.repository.AuthRepository

/** 플랫폼 구현을 받아 `data` 구현을 조립한다. HTTP 클라이언트 타입을 밖으로 내보내지 않는다. */
class SharedContainer(
    apiHost: String,
    authTokenStore: AuthTokenStore
) {
    val authRepository: AuthRepository = AuthRepositoryImpl(
        remoteDataSource = AuthRemoteDataSource(ApiClientFactory(apiHost).create()),
        tokenStore = authTokenStore
    )
}
