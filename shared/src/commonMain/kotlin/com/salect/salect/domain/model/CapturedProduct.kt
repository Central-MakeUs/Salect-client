package com.salect.salect.domain.model

/** 캡처에서 읽은 상품 정보. 읽지 못한 값은 null이다. */
data class CapturedProduct(
    val name: String?,
    val brand: String?,
    val salePrice: Long?,
    val displayedDiscountRate: Int?,
    /** 상품명의 일부 줄이 화면 밖으로 잘렸거나 인식되지 않았는지. 이때 [name]은 읽은 부분만 담는다. */
    val isNamePartial: Boolean = false
) {
    /** 상품명이나 판매가를 온전히 못 읽어 사용자가 직접 입력해야 하는지 (7-1장) */
    val isInputRequired: Boolean
        get() = name == null || isNamePartial || salePrice == null

    /** 화면에서 상품명 끝이 "..."로 잘렸는지. 잘린 이름은 온전한 이름이 아니므로 나중에 채워야 한다. */
    val isNameTruncated: Boolean
        get() = name?.trimEnd()?.let { it.endsWith("..") || it.endsWith("…") } ?: false
}
