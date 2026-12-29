package com.salect.salect.domain.policy

import com.salect.salect.domain.model.CaptureArea
import com.salect.salect.domain.model.CapturedProduct
import com.salect.salect.domain.model.RecognizedLine
import com.salect.salect.domain.model.RecognizedText
import kotlin.math.abs

/**
 * 무신사 캡처의 글자를 상품 정보로 해석한다. 화면 위쪽 제목으로 좋아요 목록과 상품 상세를 구분한다.
 *
 * - 좋아요 목록: 3열 격자에 맞는 판매가마다 바로 위의 브랜드와 상품명을 묶는다.
 *   사이에 끼는 유사 상품 광고는 격자 위치가 달라 빠진다.
 * - 상품 상세: 판매가 줄 위에 붙은 글자에서 맨 윗줄을 브랜드, 나머지를 상품명으로 본다.
 *   실제 상세 캡처로 맞추기 전의 1차 규칙이다.
 */
class CaptureTextPolicy {
    private data class Row(val text: String, val left: Int, val top: Int, val right: Int, val bottom: Int) {
        val height: Int
            get() = bottom - top

        val center: Int
            get() = (top + bottom) / 2
    }

    /** 좋아요 목록의 한 칸. 두 줄짜리 상품명에서 한 줄을 놓쳤으면 [missedArea]가 그 자리다. */
    private data class LikedCell(
        val brandRow: Row?,
        val nameRows: List<Row>,
        val priceRow: Row,
        val missedArea: CaptureArea?,
        val isFirstLineMissed: Boolean
    )

    /** 좋아요 목록의 한 열 */
    private data class LikedColumn(
        val index: Int,
        val lines: List<RecognizedLine>,
        val rows: List<Row>,
        val priceRows: List<Row>
    )

    private data class PriceMatch(val rowIndex: Int, val salePrice: Long, val displayedDiscountRate: Int?)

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
                left = group.minOf { it.left },
                top = group.minOf { it.top },
                right = group.maxOf { it.right },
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
        (text.any(Char::isLetter) || text.first() in "([") && !NOT_TITLE.containsMatchIn(text) && pricesIn(text).isEmpty()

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

    /** 판매가를 못 찾았을 때, 상세 화면의 브랜드 줄("브랜드 >")과 그 아래 붙은 글자를 모은다. */
    private fun titleRowsBelowBrand(rows: List<Row>): List<String> {
        val brandIndex = rows.indexOfFirst { isTitleText(it.text) && BRAND_LINK.containsMatchIn(it.text) }
        val titles = mutableListOf<Row>()

        if (brandIndex >= 0) {
            for (row in rows.drop(brandIndex)) {
                val previous = titles.lastOrNull() ?: row
                val isNear = row.top - previous.bottom <= maxOf(previous.height, row.height) * MAX_GAP_RATIO

                if (!isNear || !isTitleText(row.text)) break
                titles.add(row)
            }
        }
        return titles.map { it.text }
    }

    private fun parseDetail(lines: List<RecognizedLine>): CapturedProduct {
        val rows = toRows(lines)
        val price = findDiscountedPrice(rows) ?: findPlainPrice(rows)
        val titles = if (price == null) titleRowsBelowBrand(rows) else titleRowsAbove(rows, price.rowIndex)
        val hasBrand = titles.size > 1 || (titles.size == 1 && BRAND_LINK.containsMatchIn(titles.first()))

        return CapturedProduct(
            name = titles.drop(if (hasBrand) 1 else 0).joinToString(" ").ifBlank { null },
            brand = if (hasBrand) titles.first().trimEnd('>', '〉', ' ') else null,
            salePrice = price?.salePrice,
            displayedDiscountRate = price?.displayedDiscountRate
        )
    }

    private fun isLikedList(lines: List<RecognizedLine>): Boolean =
        lines.sortedBy { it.top }.take(HEADER_LINE_COUNT).joinToString(" ") { it.text }.let { header ->
            LIKED_LIST_TITLES.all { it.containsMatchIn(header) }
        }

    private fun isSyllable(text: String): Boolean = text.length == 1 && text.first() in '가'..'힣'

    /**
     * 좋아요 목록은 좁은 칸에서 단어 중간에도 줄을 바꾼다. 줄 끝이나 다음 줄 처음에 한 글자만 남으면 붙인다.
     * "백"처럼 한 글자로도 쓰는 단어가 다음 줄에 오면 띄어 둔다.
     */
    private fun joinWrapped(texts: List<String>): String =
        texts.reduce { joined, next ->
            val nextWord = next.takeWhile { it in '가'..'힣' }
            val isNextSplit = joined.last() in '가'..'힣' && isSyllable(nextWord) && nextWord !in ONE_SYLLABLE_WORDS

            if (isSyllable(joined.substringAfterLast(' ')) || isNextSplit) joined + next else "$joined $next"
        }

    /**
     * 무신사가 줄인 상품명 끝을 "..."으로 통일한다. OCR은 같은 표기를 "..", ".…", "."처럼 다르게 읽는다.
     * 점 하나는 원래 마침표일 수 있어, 둘째 줄이 칸 너비를 거의 채운 경우만 줄어든 이름으로 본다.
     */
    private fun toLikedName(nameRows: List<Row>, columnWidth: Int): String {
        val name = joinWrapped(nameRows.map { it.text })
        val tail = NAME_TAIL_DOTS.find(name)?.value.orEmpty()
        val isFilled = nameRows.size > 1 && nameRows.last().right % columnWidth >= columnWidth * MIN_FILLED_RATIO
        val isShortened = tail.count { it == '.' } > 1 || '…' in tail || (tail.isNotEmpty() && isFilled)

        return if (isShortened) name.dropLast(tail.length) + ELLIPSIS else name
    }

    /** 상단 탭과 카테고리 줄은 칸 글자와 왼쪽 끝이 비슷해 미리 뺀다. 화면 아래에도 "전체"가 있어 왼쪽 끝 것만 본다. */
    private fun withoutHeader(text: RecognizedText): List<RecognizedLine> {
        val headerBottom = text.lines
            .filter { it.left < text.imageWidth * MAX_CELL_MARGIN && LIKED_LIST_TAB.matches(it.text.trim()) }
            .maxOfOrNull { it.bottom } ?: 0

        return text.lines.filter { it.top >= headerBottom }
    }

    /** 두 줄 사이가 한 줄이 더 들어갈 만큼 벌어졌는지. OCR은 "랙"처럼 한 글자만 있는 줄을 자주 놓친다. */
    private fun isLineMissing(upper: Row, lower: Row, priceRow: Row): Boolean =
        lower.top - upper.bottom > priceRow.height * MISSING_GAP_RATIO

    /**
     * 판매가 위에 왼쪽 끝을 맞춰 있는 줄을 위에서 아래 순서로 모은다. 상품명 두 줄 중 하나는 놓쳐도 이어서 모은다.
     * 브랜드 위의 "결산 빅세일" 같은 사진 배지도 한 줄 거리에 있어, 두 줄을 모은 뒤에 벌어지면 멈춘다.
     */
    private fun cellRowsAbove(rows: List<Row>, priceRow: Row, imageWidth: Int): List<Row> {
        val cell = mutableListOf(priceRow)

        for (row in rows.filter { it.center < priceRow.center }.asReversed()) {
            val isAligned = abs(row.left - priceRow.left) <= imageWidth * MAX_LEFT_DRIFT
            val maxGap = priceRow.height * (if (cell.size <= 2) MAX_PRICE_GAP_RATIO else MAX_TITLE_GAP_RATIO)
            val isNear = cell.last().top - row.bottom <= maxGap

            if (!isAligned || !isNear) break
            cell.add(row)
        }
        return cell.drop(1).asReversed()
    }

    private fun toLikedCell(rows: List<Row>, priceRow: Row, imageWidth: Int): LikedCell {
        val titles = cellRowsAbove(rows, priceRow, imageWidth)
        val hasMissingLine = titles.isNotEmpty() && isLineMissing(titles.last(), priceRow, priceRow)
        // 브랜드와 상품명 사이는 상품명끼리의 줄 간격보다 넓다. 판매가 위에서 한 줄을 놓쳤으면 그만큼 간격을 줄여 비교한다.
        val hasBrand = titles.size > 1 && (priceRow.center - titles.last().center).let { gap ->
            val priceGap = if (hasMissingLine) gap / MISSING_LINE_GAP_RATIO else gap.toDouble()

            titles[1].center - titles[0].center > priceGap * MIN_BRAND_GAP_RATIO
        }
        val isFirstLineMissed = hasBrand && !hasMissingLine && isLineMissing(titles[0], titles[1], priceRow)
        val areaLeft = (priceRow.left - (imageWidth * AREA_MARGIN).toInt()).coerceAtLeast(0)

        return LikedCell(
            brandRow = if (hasBrand) titles.first() else null,
            nameRows = if (hasBrand) titles.drop(1) else emptyList(),
            priceRow = priceRow,
            missedArea = if (isFirstLineMissed || (hasBrand && hasMissingLine)) {
                CaptureArea(
                    left = areaLeft,
                    top = (if (isFirstLineMissed) titles.first() else titles.last()).bottom,
                    right = minOf(areaLeft + imageWidth / LIKED_LIST_COLUMNS, imageWidth),
                    bottom = (if (isFirstLineMissed) titles[1] else priceRow).top
                )
            } else {
                null
            },
            isFirstLineMissed = isFirstLineMissed
        )
    }

    /**
     * 놓친 줄이 있는 칸의 상품명. 다시 읽었으면 잇는다. 둘째 줄을 끝내 못 읽었으면 읽은 데까지에 "..."을 붙인다.
     * "..."이 없으면 서버가 전체 이름으로 보고 가격을 기록한다. 첫 줄을 못 읽으면 남길 앞부분이 없어 null이다.
     */
    private fun toMissedName(cell: LikedCell, columnWidth: Int, reread: String?): String? =
        if (cell.isFirstLineMissed) {
            reread?.let { joinWrapped(listOf(it.removeSuffix(ELLIPSIS), toLikedName(cell.nameRows, columnWidth))) }
        } else {
            joinWrapped(cell.nameRows.map { it.text } + listOfNotNull(reread)) + (if (reread == null) ELLIPSIS else "")
        }

    // 브랜드가 없으면 칸 위쪽이 잘린 것이라 상품명도 일부일 수 있다. 직접 입력받는다.
    private fun toLikedProduct(cell: LikedCell, columnWidth: Int, reread: String?): CapturedProduct =
        CapturedProduct(
            name = when {
                cell.brandRow == null -> null
                cell.missedArea != null -> toMissedName(cell, columnWidth, reread)
                else -> toLikedName(cell.nameRows, columnWidth)
            },
            brand = cell.brandRow?.text,
            salePrice = pricesIn(cell.priceRow.text).last(),
            displayedDiscountRate = DISCOUNT_RATE.find(cell.priceRow.text)?.let { it.groupValues[1].toInt() },
            isNamePartial = cell.missedArea != null && reread == null
        )

    /** 상품명 아래에 좋아요 수가 보이는지. 안 보이면 화면 끝에서 잘린 칸이라 상품명도 이어질 수 있다. */
    private fun hasLikeCountBelow(lines: List<RecognizedLine>, nameRow: Row): Boolean =
        lines.any { line ->
            line.top > nameRow.bottom && line.top - nameRow.bottom <= nameRow.height * MAX_LIKE_COUNT_GAP_RATIO &&
                line.text.any(Char::isDigit) && line.text.none { it in '가'..'힣' && it !in LIKE_COUNT_UNITS }
        }

    /** 판매가 아래에 붙는 좋아요 수, 쿠폰, 도착 안내인지 */
    private fun isBelowPrice(row: Row, priceRows: List<Row>): Boolean =
        priceRows.any { row.top >= it.center && row.top - it.bottom <= it.height * MAX_PRICE_FOOTER_RATIO }

    /** 화면 아래가 잘리거나 버튼에 가려 가격만 안 보이는 칸. 읽은 브랜드와 상품명은 남긴다. */
    private fun cellsWithoutPrice(column: LikedColumn, used: Set<Row>, imageWidth: Int): List<List<Row>> {
        val cells = mutableListOf<MutableList<Row>>()
        // 가격이 없으면 광고나 카테고리와 구별할 단서가 적어, 왼쪽 끝을 더 엄격하게 본다.
        val minLeft = column.index * (imageWidth / LIKED_LIST_COLUMNS) + imageWidth * MIN_UNPRICED_CELL_MARGIN
        val rows = column.rows.filter {
            it !in used && it.left >= minLeft && it.text.any(Char::isLetter) && !isBelowPrice(it, column.priceRows)
        }

        rows.forEach { row ->
            val previous = cells.lastOrNull()?.last()
            val isSameCell = previous != null && row.top - previous.bottom <= maxOf(previous.height, row.height) &&
                abs(row.left - previous.left) <= imageWidth * MAX_UNPRICED_LEFT_DRIFT

            if (isSameCell) cells.last().add(row) else cells.add(mutableListOf(row))
        }
        return cells.filter { it.size > 1 }
    }

    /** 아래가 잘려 이름이 더 있을 수 있으면 "..."을 붙인다. "..."이 없으면 서버가 전체 이름으로 본다. */
    private fun toUnpricedProduct(cell: List<Row>, lines: List<RecognizedLine>, columnWidth: Int): CapturedProduct {
        val name = toLikedName(cell.drop(1), columnWidth)
        val isNamePartial = !hasLikeCountBelow(lines, cell.last())

        return CapturedProduct(
            name = if (isNamePartial) name.removeSuffix(ELLIPSIS) + ELLIPSIS else name,
            brand = cell.first().text,
            salePrice = null,
            displayedDiscountRate = null,
            isNamePartial = isNamePartial
        )
    }

    private fun toLikedColumns(text: RecognizedText): List<LikedColumn> {
        val columnWidth = text.imageWidth / LIKED_LIST_COLUMNS
        val margin = (text.imageWidth * MIN_CELL_MARGIN)..(text.imageWidth * MAX_CELL_MARGIN)

        return withoutHeader(text).groupBy { it.left / columnWidth }.map { (index, lines) ->
            val rows = toRows(lines).filter { (it.left - index * columnWidth).toDouble() in margin }

            LikedColumn(
                index = index,
                lines = lines,
                rows = rows,
                priceRows = rows.filter { PRICE_END.containsMatchIn(it.text) && pricesIn(it.text).isNotEmpty() }
            )
        }
    }

    private fun parseLikedList(text: RecognizedText, rereads: Map<CaptureArea, String>): List<CapturedProduct> {
        val columnWidth = text.imageWidth / LIKED_LIST_COLUMNS
        val cells = toLikedColumns(text).flatMap { column ->
            val used = column.priceRows.flatMap { cellRowsAbove(column.rows, it, text.imageWidth) + it }.toSet()
            val pricedCells = column.priceRows.map { priceRow ->
                val cell = toLikedCell(column.rows, priceRow, text.imageWidth)

                Triple(priceRow, column.index, toLikedProduct(cell, columnWidth, cell.missedArea?.let(rereads::get)))
            }

            pricedCells + cellsWithoutPrice(column, used, text.imageWidth).map { cell ->
                Triple(cell.last(), column.index, toUnpricedProduct(cell, column.lines, columnWidth))
            }
        }

        return sortByGridOrder(cells)
    }

    /** 상품명 줄 수에 따라 가격 높이가 달라, 가까운 높이는 같은 줄로 보고 왼쪽부터 놓는다. */
    private fun sortByGridOrder(cells: List<Triple<Row, Int, CapturedProduct>>): List<CapturedProduct> {
        val gridRows = mutableListOf<MutableList<Triple<Row, Int, CapturedProduct>>>()

        cells.sortedBy { it.first.top }.forEach { cell ->
            val anchor = gridRows.lastOrNull()?.first()?.first

            if (anchor != null && cell.first.top - anchor.top <= anchor.height * MAX_GRID_ROW_RATIO) {
                gridRows.last().add(cell)
            } else {
                gridRows.add(mutableListOf(cell))
            }
        }
        return gridRows.flatMap { gridRow -> gridRow.sortedBy { it.second }.map { it.third } }
    }

    /** 좋아요 목록에서 상품명 한 줄을 놓친 자리들. 이 부분만 다시 읽어 [parse]에 넘긴다. */
    fun findMissedLines(text: RecognizedText): List<CaptureArea> =
        if (isLikedList(text.lines)) {
            toLikedColumns(text).flatMap { column ->
                column.priceRows.mapNotNull { toLikedCell(column.rows, it, text.imageWidth).missedArea }
            }
        } else {
            emptyList()
        }

    /** 좋아요 목록이면 브랜드와 상품명이나 가격이 보이는 상품을 모두, 상세면 상품 하나를 돌려준다. */
    fun parse(text: RecognizedText, rereads: Map<CaptureArea, String> = emptyMap()): List<CapturedProduct> =
        if (isLikedList(text.lines)) parseLikedList(text, rereads) else listOf(parseDetail(text.lines))

    private companion object {
        const val MIN_PRICE = 100L

        const val MAX_GAP_RATIO = 2

        const val HEADER_LINE_COUNT = 8

        const val LIKED_LIST_COLUMNS = 3

        /** 칸 왼쪽 여백의 이미지 너비 대비 비율. 실제 캡처에서 약 3%이고 광고 칸은 이 범위를 벗어난다. */
        const val MIN_CELL_MARGIN = 0.016

        const val MAX_CELL_MARGIN = 0.045

        const val MIN_UNPRICED_CELL_MARGIN = 0.02

        const val MAX_UNPRICED_LEFT_DRIFT = 0.006

        /** 기울게 읽힌 줄은 왼쪽 끝이 최대 16픽셀(약 1.4%) 밀린다. */
        const val MAX_LEFT_DRIFT = 0.016

        /** 다시 읽을 자리는 판매가 왼쪽 끝보다 이만큼 넓게 잡는다. */
        const val AREA_MARGIN = 0.02

        /** 줄 간격은 판매가 높이의 0.9배 이하이고, 한 줄을 놓치면 1.9배 이상으로 벌어진다. */
        const val MISSING_GAP_RATIO = 1.3

        /** 상품명 둘째 줄을 놓치면 판매가까지의 간격이 판매가 높이의 약 2.1배, 칸과 칸 사이는 4배 이상이다. */
        const val MAX_PRICE_GAP_RATIO = 2.5

        /** 브랜드와 상품명 사이는 판매가 높이의 약 0.8배, 사진 배지와 브랜드 사이는 약 2배다. */
        const val MAX_TITLE_GAP_RATIO = 1.0

        /** 상품명과 좋아요 수 사이에는 판매가 한 줄이 있어, 상품명 높이의 약 2.8배다. */
        const val MAX_LIKE_COUNT_GAP_RATIO = 4

        /** 상품명 한 줄을 놓쳤을 때 판매가까지의 간격이 늘어나는 비율 */
        const val MISSING_LINE_GAP_RATIO = 1.8

        /** 실제 캡처에서 브랜드는 0.9 이상, 상품명끼리는 0.8 이하다. */
        const val MIN_BRAND_GAP_RATIO = 0.84

        const val MAX_GRID_ROW_RATIO = 4

        /** 줄어든 상품명의 오른쪽 끝은 칸 너비의 85~93%에 있다. 점을 덜 읽으면 조금 짧아진다. */
        const val MIN_FILLED_RATIO = 0.82

        /** 좋아요 수, 쿠폰, 도착 안내는 판매가 아래로 판매가 높이의 약 4.4배 안에 있다. 다음 칸은 6배보다 멀다. */
        const val MAX_PRICE_FOOTER_RATIO = 5

        const val LIKE_COUNT_UNITS = "천만"

        const val ELLIPSIS = "..."

        /** 옵션마다 값이 다르면 "59,640원~"처럼 물결표가 붙는다. */
        val PRICE_END = Regex("원 ?[~∼〜-]?\\s*$")

        val NAME_TAIL_DOTS = Regex("[.…][.… ]*$")

        val ONE_SYLLABLE_WORDS = setOf("백", "톱", "탑", "캡", "햇", "진", "숄", "팩", "힐")

        val LIKED_LIST_TAB = Regex("상품 ?[0-9]+|전체")

        val LIKED_LIST_TITLES = listOf(Regex("좋아요"), Regex("최근 ?본"))

        /** 천 단위 쉼표가 있는 금액. OCR이 쉼표를 마침표로 읽거나 뒤에 공백을 넣는 경우도 받는다. */
        val PRICE = Regex("(?<![0-9,.])([0-9]{1,3}(?:[,.] ?[0-9]{3})+)(?![0-9])")

        val BRAND_LINK = Regex("[>〉] ?$")

        val DISCOUNT_RATE = Regex("(?<![0-9])([1-9][0-9]?) ?%")

        val NOT_SALE_PRICE = Regex("쿠폰|적립|배송|최대|무이자|개월|후기|리뷰|이상|결제|나의|첫 ?구매")

        /** 상태 표시줄 시각, 사진 순번, 평점, 카테고리 경로, 배지 등 상품명이 아닌 글자 */
        val NOT_TITLE = Regex("^[0-9]{1,2}:[0-9]{2}|^[0-9]+ ?/ ?[0-9]+$|후기|리뷰|[★☆]|[>〉] ?[^ >〉]|배송|쿠폰|적립")
    }
}
