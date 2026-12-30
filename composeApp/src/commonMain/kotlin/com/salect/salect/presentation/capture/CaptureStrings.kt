package com.salect.salect.presentation.capture

import kotlin.math.roundToLong

/** 문구는 iOS의 `CaptureStrings.swift`와 맞춘다. */
internal object CaptureStrings {
    const val PICK = "캡처 고르기"

    const val EMPTY = "무신사 상품 상세나 좋아요 목록 화면을 캡처해 골라 주세요."

    const val READING = "읽는 중이에요"

    const val FAILED = "읽을 수 없는 캡처예요"

    const val FAILED_RETRYABLE = "캡처를 읽지 못했어요. 다시 골라 주세요."

    const val CONFIRM = "확인"

    const val NO_PRODUCT = "상품을 찾지 못했어요"

    const val NAME = "상품명"

    const val BRAND = "브랜드"

    const val SALE_PRICE = "판매가"

    const val DISPLAYED_DISCOUNT_RATE = "표시 할인율"

    const val CAPTURED_AT = "캡처한 시각"

    const val NO_CAPTURED_AT = "알 수 없음"

    const val NO_DISCOUNT = "표시 없음"

    const val MISSING = "못 읽음"

    const val PARTIAL = "(일부만 읽음)"

    const val INPUT_REQUIRED = "입력 필요"

    const val RAW_TEXT = "읽은 글자 전체"

    /** 화면 낭독기가 읽는 [RAW_TEXT]의 상태. iOS는 `DisclosureGroup`이 알려 준다. */
    const val EXPANDED = "펼쳐짐"

    const val COLLAPSED = "접힘"

    fun summary(count: Int, seconds: Double): String {
        val hundredths = (seconds * 100).roundToLong()

        return "상품 ${count}개 · ${hundredths / 100}.${(hundredths % 100).toString().padStart(2, '0')}초"
    }

    fun readFailure(count: Int): String = "캡처 ${count}장을 읽지 못했어요"

    fun tooManyImages(limit: Int): String = "한 번에 ${limit}장까지 고를 수 있어요"
}
