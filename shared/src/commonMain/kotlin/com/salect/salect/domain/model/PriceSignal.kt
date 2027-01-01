package com.salect.salect.domain.model

/** 목록에서 한 줄로 보여 주는 가격 판단. */
enum class PriceSignal {
    /** 기록된 최저가보다 몇 % 낮다. */
    LOWER,

    /** 기록된 가격보다 낮지만 차이가 1%가 안 된다. */
    LOWEST,

    /** 기록된 최저가와 거의 같다. */
    SIMILAR,

    /** 기록된 최저가보다 몇 % 비싸다. */
    HIGHER,

    /** 비교할 기록이 부족하다. */
    INSUFFICIENT
}
