package com.salect.salect.domain.policy

import com.salect.salect.domain.model.CapturedProduct
import com.salect.salect.domain.model.RecognizedLine

/**
 * 무신사 상품 상세 캡처의 글자를 상품 정보로 해석한다.
 *
 * 판매가 줄을 먼저 찾고, 그 위에 붙어 있는 글자 묶음에서 맨 윗줄을 브랜드, 나머지를 상품명으로 본다.
 * 실제 캡처로 맞추기 전의 1차 규칙이며, 좋아요 목록 캡처는 아직 해석하지 않는다.
 */
class CaptureTextPolicy {
    private data class Row(val text: String, val top: Int, val bottom: Int) {
        val height: Int
            get() = bottom - top
    }

    private data class PriceMatch(val rowIndex: Int, val salePrice: Long, val discountRate: Int?)

    private fun toRows(lines: List<RecognizedLine>): List<Row> {
        val groups = mutableListOf<MutableList<RecognizedLine>>()

        lines.filter { it.text.isNotBlank() }.sortedBy { it.top + it.bottom }.forEach { line ->
            val anchor = groups.lastOrNull()?.first()
            val center = (line.top + line.bottom) / 2

            if (anchor != null && center in anchor.top..anchor.bottom) {
                groups.last().add(line)
            } else {
                groups.add(mutableListOf(line))
            }
        }
        return groups.map { group ->
            Row(
                text = group.sortedBy { it.left }.joinToString(" ") { it.text.trim() },
                top = group.minOf { it.top },
                bottom = group.maxOf { it.bottom }
            )
        }
    }

    private fun pricesIn(text: String): List<Long> =
        PRICE.findAll(text)
            .mapNotNull { match -> match.groupValues[1].filter(Char::isDigit).toLongOrNull() }
            .filter { it >= MIN_PRICE }
            .toList()

    private fun findDiscountedPrice(rows: List<Row>): PriceMatch? =
        rows.withIndex().firstNotNullOfOrNull { (index, row) ->
            val rate = DISCOUNT_RATE.find(row.text)
            val price = rate?.let { pricesIn(row.text.substring(it.range.last + 1)).firstOrNull() }

            if (price == null || NOT_SALE_PRICE.containsMatchIn(row.text)) {
                null
            } else {
                PriceMatch(index, price, rate.groupValues[1].toInt())
            }
        }

    private fun findPlainPrice(rows: List<Row>): PriceMatch? =
        rows.withIndex().firstNotNullOfOrNull { (index, row) ->
            val price = pricesIn(row.text).minOrNull()

            if (price == null || NOT_SALE_PRICE.containsMatchIn(row.text)) {
                null
            } else {
                PriceMatch(index, price, null)
            }
        }

    private fun isTitleText(text: String): Boolean =
        text.any(Char::isLetter) && !NOT_TITLE.containsMatchIn(text) && pricesIn(text).isEmpty()

    /** 판매가 바로 위에서부터, 줄 간격이 벌어지기 전까지의 글자를 위에서 아래 순서로 모은다. */
    private fun titleRowsAbove(rows: List<Row>, priceRowIndex: Int): List<String> {
        val titles = mutableListOf<Row>()
        var previous = rows[priceRowIndex]

        for (row in rows.subList(0, priceRowIndex).asReversed()) {
            val isNear = previous.top - row.bottom <= maxOf(previous.height, row.height) * MAX_GAP_RATIO

            if (!isNear) break
            if (isTitleText(row.text)) titles.add(row)
            previous = row
        }
        return titles.asReversed().map { it.text }
    }

    fun parse(lines: List<RecognizedLine>): CapturedProduct {
        val rows = toRows(lines)
        val price = findDiscountedPrice(rows) ?: findPlainPrice(rows)
        val titles = price?.let { titleRowsAbove(rows, it.rowIndex) }.orEmpty()
        val hasBrand = titles.size > 1

        return CapturedProduct(
            name = titles.drop(if (hasBrand) 1 else 0).joinToString(" ").ifBlank { null },
            brand = if (hasBrand) titles.first().trimEnd('>', '〉', ' ') else null,
            salePrice = price?.salePrice,
            displayedDiscountRate = price?.discountRate
        )
    }

    private companion object {
        const val MIN_PRICE = 100L

        const val MAX_GAP_RATIO = 2

        /** 천 단위 쉼표가 있는 금액. OCR이 쉼표를 마침표로 읽거나 뒤에 공백을 넣는 경우도 받는다. */
        val PRICE = Regex("(?<![0-9,.])([0-9]{1,3}(?:[,.] ?[0-9]{3})+)(?![0-9])")

        val DISCOUNT_RATE = Regex("(?<![0-9])([1-9][0-9]?) ?%")

        val NOT_SALE_PRICE = Regex("쿠폰|적립|배송|최대|무이자|개월|후기|리뷰|이상|결제|나의|첫 ?구매")

        /** 상태 표시줄 시각, 사진 순번, 평점, 카테고리 경로, 배지 등 상품명이 아닌 글자 */
        val NOT_TITLE = Regex("^[0-9]{1,2}:[0-9]{2}|^[0-9]+ ?/ ?[0-9]+$|후기|리뷰|[★☆]|[>〉] ?[^ >〉]|배송|쿠폰|적립")
    }
}
