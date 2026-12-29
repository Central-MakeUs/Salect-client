package com.salect.salect.presentation.component

/** 가격과 할인율 표시 형식. 화면에서 문자열을 직접 조립하지 않고 이 포매터를 쓴다(12-3장). */
object SalectPriceFormatter {
    private val thousands = Regex("\\B(?=(\\d{3})+$)")

    fun price(amount: Long): String = "${amount.toString().replace(thousands, ",")}원"

    fun discountRate(percent: Int): String = "$percent%"
}
