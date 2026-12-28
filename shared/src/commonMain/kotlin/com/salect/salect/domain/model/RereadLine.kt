package com.salect.salect.domain.model

/**
 * 놓친 상품명 줄을 다시 읽은 결과. [text]는 끝의 점을 뺀 글자이고, 믿을 만큼 읽지 못했으면 null이다.
 * [isShortened]는 줄 끝에 "..."이 보였는지다. 글자를 못 믿어도 "..."은 확인될 수 있다.
 */
data class RereadLine(
    val text: String?,
    val isShortened: Boolean
)
