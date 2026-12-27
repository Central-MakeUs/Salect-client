package com.salect.salect.domain.policy

import com.salect.salect.domain.model.CapturedProduct
import com.salect.salect.domain.model.RecognizedLine
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertFalse
import kotlin.test.assertNull
import kotlin.test.assertTrue

class CaptureTextPolicyTest {
    private val policy = CaptureTextPolicy()

    private fun line(text: String, top: Int, left: Int = 40, height: Int = 40) =
        RecognizedLine(text = text, left = left, top = top, right = left + 300, bottom = top + height)

    private val header = listOf(
        line("9:41", top = 20),
        line("1 / 8", top = 1200, left = 1000),
        line("브랜드 A >", top = 1400),
        line("릴렉스드 코튼 셔츠", top = 1460),
        line("4.8 후기 1,234", top = 1520)
    )

    @Test
    fun `할인 상품은 할인율 뒤의 금액을 판매가로 읽는다`() {
        val product = policy.parse(
            header + line("59,900원", top = 1580) + line("30%", top = 1640) +
                line("41,930원", top = 1642, left = 400) + line("쿠폰 적용 시 38,000원", top = 1700)
        )

        assertEquals(CapturedProduct("릴렉스드 코튼 셔츠", "브랜드 A", 41_930, 30), product)
        assertFalse(product.isInputRequired)
    }

    @Test
    fun `정가와 할인율과 판매가가 한 줄이어도 판매가를 읽는다`() {
        val product = policy.parse(header + line("59,900원 30% 41,930원", top = 1580))

        assertEquals(41_930, product.salePrice)
        assertEquals(30, product.displayedDiscountRate)
    }

    @Test
    fun `할인이 없으면 처음 나온 금액이 판매가다`() {
        val product = policy.parse(header + line("59,900원", top = 1580) + line("1,000원 적립", top = 1640))

        assertEquals(59_900, product.salePrice)
        assertNull(product.displayedDiscountRate)
    }

    @Test
    fun `쿠폰과 적립 금액은 판매가로 보지 않는다`() {
        val product = policy.parse(header + line("20% 쿠폰 5,000원", top = 1580) + line("59,900원", top = 1640))

        assertEquals(59_900, product.salePrice)
    }

    @Test
    fun `쉼표를 마침표로 읽거나 공백이 끼어도 금액을 읽는다`() {
        assertEquals(41_930, policy.parse(header + line("30% 41.930원", top = 1580)).salePrice)
        assertEquals(1_259_000, policy.parse(header + line("30% 1,259, 000원", top = 1580)).salePrice)
    }

    @Test
    fun `두 줄 상품명은 이어 붙인다`() {
        val product = policy.parse(
            listOf(
                line("브랜드 A >", top = 1400),
                line("릴렉스드 코튼 셔츠", top = 1460),
                line("3 COLOR", top = 1510),
                line("41,930원", top = 1570)
            )
        )

        assertEquals("브랜드 A", product.brand)
        assertEquals("릴렉스드 코튼 셔츠 3 COLOR", product.name)
    }

    @Test
    fun `멀리 떨어진 사진 속 글자는 상품명에 넣지 않는다`() {
        val product = policy.parse(
            listOf(line("SEASON OFF", top = 600)) + header + line("41,930원", top = 1580)
        )

        assertEquals("브랜드 A", product.brand)
        assertEquals("릴렉스드 코튼 셔츠", product.name)
    }

    @Test
    fun `가격이 없으면 입력이 필요하다`() {
        val product = policy.parse(header)

        assertNull(product.salePrice)
        assertTrue(product.isInputRequired)
    }

    @Test
    fun `상품명이 없으면 입력이 필요하다`() {
        val product = policy.parse(listOf(line("30% 41,930원", top = 1580)))

        assertNull(product.name)
        assertEquals(41_930, product.salePrice)
        assertTrue(product.isInputRequired)
    }

    @Test
    fun `글자가 하나도 없으면 모두 비어 있다`() {
        assertEquals(CapturedProduct(null, null, null, null), policy.parse(emptyList()))
    }
}
