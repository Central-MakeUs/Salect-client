package com.salect.salect.data.repository

import com.salect.salect.data.mapper.toDomain
import com.salect.salect.data.remote.AuthorizedRequester
import com.salect.salect.data.remote.CombinationRemoteDataSource
import com.salect.salect.domain.common.AppResult
import com.salect.salect.domain.model.SavedCombination
import com.salect.salect.domain.repository.CombinationRepository

internal class CombinationRepositoryImpl(
    private val remoteDataSource: CombinationRemoteDataSource,
    private val authorizedRequester: AuthorizedRequester
) : CombinationRepository {
    override suspend fun getSavedCombinations(): AppResult<List<SavedCombination>> =
        authorizedRequester.request { token ->
            remoteDataSource.getSavedCombinations(token).combinations.map { it.toDomain() }
        }
}
