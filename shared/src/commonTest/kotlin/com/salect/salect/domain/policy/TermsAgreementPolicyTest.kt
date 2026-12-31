package com.salect.salect.domain.policy

import com.salect.salect.domain.model.Terms
import kotlin.test.Test
import kotlin.test.assertFalse
import kotlin.test.assertTrue

class TermsAgreementPolicyTest {
    private val policy = TermsAgreementPolicy()

    private val service = Terms("SERVICE", "1", "이용약관", "https://example.com/s", isRequired = true)

    private val privacy = Terms("PRIVACY", "1", "개인정보", "https://example.com/p", isRequired = true)

    private val marketing = Terms("MARKETING", "1", "마케팅", "https://example.com/m", isRequired = false)

    private val terms = listOf(service, privacy, marketing)

    @Test
    fun `필수 약관에 모두 동의하면 선택 약관과 관계없이 가입할 수 있다`() {
        assertTrue(policy.canSignUp(terms, listOf(privacy, service)))
        assertTrue(policy.canSignUp(terms, terms))
    }

    @Test
    fun `필수 약관이 하나라도 빠지면 가입할 수 없다`() {
        assertFalse(policy.canSignUp(terms, listOf(service, marketing)))
        assertFalse(policy.canSignUp(terms, emptyList()))
    }

    @Test
    fun `약관을 불러오지 못했으면 가입할 수 없다`() {
        assertFalse(policy.canSignUp(emptyList(), emptyList()))
    }
}
