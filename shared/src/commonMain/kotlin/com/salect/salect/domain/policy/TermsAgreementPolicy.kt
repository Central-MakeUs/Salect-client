package com.salect.salect.domain.policy

import com.salect.salect.domain.model.Terms

/** 필수 약관에 모두 동의해야 가입할 수 있다. 동의를 받지 않는 약관은 따지지 않는다. */
class TermsAgreementPolicy {
    /** 약관을 불러오지 못했으면([terms]가 비었으면) 가입할 수 없다. */
    fun canSignUp(terms: List<Terms>, agreedTerms: List<Terms>): Boolean =
        terms.isNotEmpty() && agreedTerms.containsAll(terms.filter { it.isAgreementNeeded && it.isRequired })
}
