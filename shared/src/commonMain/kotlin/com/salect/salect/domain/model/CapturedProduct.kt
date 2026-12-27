package com.salect.salect.domain.model

/** 캡처에서 읽은 상품 정보. 읽지 못한 값은 null이다. */
data class CapturedProduct(
    val name: String?,
    val brand: String?,
    val salePrice: Long?,
    val displayedDiscountRate: Int?
) {
    /** 상품명이나 판매가를 못 읽어 사용자가 직접 입력해야 하는지 (7-1장) */
    val isInputRequired: Boolean
        get() = name == null || salePrice == null
}
