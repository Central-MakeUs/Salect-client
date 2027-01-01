package com.salect.salect.data.repository

import com.salect.salect.data.mapper.toAppError
import com.salect.salect.data.mapper.toDomain
import com.salect.salect.data.remote.TermsRemoteDataSource
import com.salect.salect.domain.common.AppResult
import com.salect.salect.domain.model.Terms
import com.salect.salect.domain.repository.TermsRepository
import kotlinx.coroutines.CancellationException

internal class TermsRepositoryImpl(
    private val remoteDataSource: TermsRemoteDataSource
) : TermsRepository {
    override suspend fun getTerms(): AppResult<List<Terms>> =
        try {
            AppResult.Success(remoteDataSource.getTerms().map { it.toDomain() })
        } catch (e: CancellationException) {
            throw e
        } catch (e: Exception) {
            AppResult.Failure(e.toAppError())
        }
}
