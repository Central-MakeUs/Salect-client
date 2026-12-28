package com.salect.salect.domain.model

/** 캡처에서 읽은 상품 정보. 읽지 못한 값은 null이다. */
data class CapturedProduct(
    /**
     * 무신사가 줄여 보여 준 이름과 둘째 줄을 못 읽은 이름은 "..."으로 끝난다.
     * 서버가 이 표기로 전체 이름인지 판단한다.
     */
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
}
