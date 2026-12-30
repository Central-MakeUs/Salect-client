package com.salect.salect.data.mapper

import com.salect.salect.data.remote.TermsAgreementDto
import com.salect.salect.data.remote.TermsDto
import com.salect.salect.domain.model.Terms

internal fun TermsDto.toDomain(): Terms =
    Terms(type = type, version = version, title = title, url = url, isRequired = isRequired)

internal fun Terms.toAgreementDto(): TermsAgreementDto = TermsAgreementDto(type = type, version = version)
