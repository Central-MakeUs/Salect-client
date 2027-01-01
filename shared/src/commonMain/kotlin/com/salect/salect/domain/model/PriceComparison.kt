package com.salect.salect.domain.model

/** 지금 판매가를 이전 가격 기록과 비교한 값. [reliability]가 INSUFFICIENT면 나머지는 모두 null이다. */
data class PriceComparison(
    val reliability: PriceReliability,
    val lowestRecordedPrice: Long?,
    /** 최저가가 기록된 한국 날짜(yyyy-MM-dd) */
    val lowestRecordedOn: String?,
    /** 양수면 기록된 최저가보다 싸고, 음수면 비싸다. 서버가 반올림한 정수(%)다. */
    val realDiscountRate: Int?
)
