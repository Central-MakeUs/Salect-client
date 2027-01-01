package com.salect.salect.domain.policy

import com.salect.salect.domain.model.Terms
import kotlin.test.Test
import kotlin.test.assertFalse
import kotlin.test.assertTrue

class TermsAgreementPolicyTest {
    private val policy = TermsAgreementPolicy()

    private val service = makeTerms("SERVICE", isRequired = true)

    private val age = makeTerms("AGE_OVER_14", isRequired = true)

    private val benefit = makeTerms("BENEFIT_NOTIFICATION", isRequired = false)

    private val privacy = makeTerms("PRIVACY", isRequired = true, isAgreementNeeded = false)

    private val terms = listOf(service, age, benefit, privacy)

    private fun makeTerms(type: String, isRequired: Boolean, isAgreementNeeded: Boolean = true) =
        Terms(type, "1", type, "https://example.com", isRequired, isAgreementNeeded)

    @Test
    fun `필수 약관에 모두 동의하면 선택 약관과 관계없이 가입할 수 있다`() {
        assertTrue(policy.canSignUp(terms, listOf(age, service)))
        assertTrue(policy.canSignUp(terms, listOf(service, age, benefit)))
    }

    @Test
    fun `필수 약관이 하나라도 빠지면 가입할 수 없다`() {
        assertFalse(policy.canSignUp(terms, listOf(service, benefit)))
        assertFalse(policy.canSignUp(terms, emptyList()))
    }

    @Test
    fun `동의를 받지 않는 약관은 필수로 표시돼도 따지지 않는다`() {
        assertTrue(policy.canSignUp(listOf(service, privacy), listOf(service)))
        assertFalse(policy.canSignUp(listOf(service, privacy), listOf(privacy)))
    }

    @Test
    fun `약관을 불러오지 못했으면 가입할 수 없다`() {
        assertFalse(policy.canSignUp(emptyList(), emptyList()))
    }
}
