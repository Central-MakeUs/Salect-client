package com.salect.salect.domain.policy

import com.salect.salect.domain.model.CapturedProduct
import com.salect.salect.domain.model.RecognizedLine
import com.salect.salect.domain.model.RecognizedText
import com.salect.salect.domain.model.RereadLine
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertFalse
import kotlin.test.assertNull
import kotlin.test.assertTrue

class CaptureTextPolicyTest {
    private val policy = CaptureTextPolicy()

    private val header = listOf(
        line("9:41", top = 20),
        line("1 / 8", top = 1200, left = 1000),
        line("브랜드 A >", top = 1400),
        line("릴렉스드 코튼 셔츠", top = 1460),
        line("4.8 후기 1,234", top = 1520)
    )

    private val knit = product("워시드 코튼 니트, 블랙", 138_600, 30)

    private val halfSleeve = product("캐시미어 하프 슬리브, 블랙", 88_000)

    private val waistCut = product("웨이스트 컷 티셔츠, 그레이", 58_000)

    private fun line(text: String, top: Int, left: Int = 40, height: Int = 40) =
        RecognizedLine(text = text, left = left, top = top, right = left + 300, bottom = top + height)

    private fun parseDetail(lines: List<RecognizedLine>): CapturedProduct =
        policy.parse(RecognizedText(lines, imageWidth = 1179)).single()

    private fun product(name: String?, price: Long, rate: Int? = null, brand: String? = "브라운야드") =
        CapturedProduct(name, brand, price, rate)

    /** 와기 상품의 상품명 둘째 줄만 바꿔 읽은 이름 */
    private fun likedName(secondLine: String, right: Int): String? {
        val text = EllipsisLikedListCaptures.withMissedLine
        val lines = text.lines.map { line ->
            if (line.text.startsWith("Architect Pants")) line.copy(text = secondLine, right = right) else line
        }

        return policy.parse(text.copy(lines = lines)).first { it.brand == "와기" }.name
    }

    @Test
    fun `할인 상품은 할인율 뒤의 금액을 판매가로 읽는다`() {
        val product = parseDetail(
            header + line("59,900원", top = 1580) + line("30%", top = 1640) +
                line("41,930원", top = 1642, left = 400) + line("쿠폰 적용 시 38,000원", top = 1700)
        )

        assertEquals(CapturedProduct("릴렉스드 코튼 셔츠", "브랜드 A", 41_930, 30), product)
        assertFalse(product.isInputRequired)
    }

    @Test
    fun `정가와 할인율과 판매가가 한 줄이어도 판매가를 읽는다`() {
        val product = parseDetail(header + line("59,900원 30% 41,930원", top = 1580))

        assertEquals(41_930, product.salePrice)
        assertEquals(30, product.displayedDiscountRate)
    }

    @Test
    fun `할인이 없으면 처음 나온 금액이 판매가다`() {
        val product = parseDetail(header + line("59,900원", top = 1580) + line("1,000원 적립", top = 1640))

        assertEquals(59_900, product.salePrice)
        assertNull(product.displayedDiscountRate)
    }

    @Test
    fun `쿠폰과 적립 금액은 판매가로 보지 않는다`() {
        val product = parseDetail(header + line("20% 쿠폰 5,000원", top = 1580) + line("59,900원", top = 1640))

        assertEquals(59_900, product.salePrice)
    }

    @Test
    fun `쉼표를 마침표로 읽거나 공백이 끼어도 금액을 읽는다`() {
        assertEquals(41_930, parseDetail(header + line("30% 41.930원", top = 1580)).salePrice)
        assertEquals(1_259_000, parseDetail(header + line("30% 1,259, 000원", top = 1580)).salePrice)
    }

    @Test
    fun `두 줄 상품명은 이어 붙인다`() {
        val product = parseDetail(
            listOf(
                line("브랜드 A >", top = 1400),
                line("릴렉스드 코튼 셔츠", top = 1460),
                line("3 COLOR", top = 1510),
                line("41,930원", top = 1570)
            )
        )

        assertEquals("브랜드 A", product.brand)
        assertEquals("릴렉스드 코튼 셔츠 3 COLOR", product.name)
    }

    @Test
    fun `글자 없이 괄호로 시작하는 둘째 줄도 상품명에 넣는다`() {
        val product = parseDetail(
            listOf(
                line("브랜드 A >", top = 1400),
                line("루즈핏 워크팬츠 Black", top = 1460),
                line("(30,32,34)", top = 1510),
                line("41,930원", top = 1570)
            )
        )

        assertEquals("루즈핏 워크팬츠 Black (30,32,34)", product.name)
    }

    @Test
    fun `멀리 떨어진 사진 속 글자는 상품명에 넣지 않는다`() {
        val product = parseDetail(
            listOf(line("SEASON OFF", top = 600)) + header + line("41,930원", top = 1580)
        )

        assertEquals("브랜드 A", product.brand)
        assertEquals("릴렉스드 코튼 셔츠", product.name)
    }

    @Test
    fun `가격이 없어도 읽은 상품명과 브랜드는 남긴다`() {
        val product = parseDetail(header)

        assertEquals("브랜드 A", product.brand)
        assertEquals("릴렉스드 코튼 셔츠", product.name)

        assertNull(product.salePrice)
        assertTrue(product.isInputRequired)
    }

    @Test
    fun `상품명이 없으면 입력이 필요하다`() {
        val product = parseDetail(listOf(line("30% 41,930원", top = 1580)))

        assertNull(product.name)
        assertEquals(41_930, product.salePrice)
        assertTrue(product.isInputRequired)
    }

    @Test
    fun `글자가 하나도 없으면 모두 비어 있다`() {
        assertEquals(CapturedProduct(null, null, null, null), parseDetail(emptyList()))
    }

    @Test
    fun `좋아요 목록에서 담은 상품만 읽고 유사 상품 광고는 뺀다`() {
        // "챠골"은 OCR이 "챠콜"을 잘못 읽은 그대로다.
        assertEquals(
            listOf(
                product("워시드 셔츠, 챠골", 148_000),
                product("워시드 티셔츠, 다크 네이비", 68_000),
                product("레더 슬라이드, 블랙", 208_600, 30)
            ),
            policy.parse(LikedListCaptures.withAdHeader)
        )
    }

    @Test
    fun `광고 제목이 화면 밖으로 밀려도 광고 상품을 뺀다`() {
        assertEquals(listOf(knit, halfSleeve, waistCut), policy.parse(LikedListCaptures.withoutAdHeader))
    }

    @Test
    fun `여러 줄의 좋아요 목록을 위에서부터 읽는다`() {
        assertEquals(
            listOf(
                knit, halfSleeve, waistCut,
                product("워시드 백팩, 올리브 그레이", 198_000),
                product("컷 오프 하프 슬리브, 카키", 58_000),
                product("레귤러 데님, 라이트 블루", 258_000)
            ),
            policy.parse(LikedListCaptures.twoRows)
        )
    }

    @Test
    fun `목록 위쪽이 잘려 브랜드가 없으면 상품명을 믿지 않고 입력을 요청한다`() {
        val cut = LikedListCaptures.twoRows.let { text ->
            text.copy(lines = text.lines.filterNot { it.text == "브라운야드" && it.top < 600 })
        }
        val products = policy.parse(cut).take(3)

        assertEquals(listOf<Long?>(138_600, 88_000, 58_000), products.map { it.salePrice })
        assertTrue(products.all { it.name == null && it.brand == null && it.isInputRequired })
    }

    @Test
    fun `목록에서 가격만 안 보이는 상품은 상품명을 남기고 가격 입력을 요청한다`() {
        val hidden = LikedListCaptures.twoRows.let { text ->
            text.copy(lines = text.lines.filterNot { it.top in 1_851..2_399 && it.text.endsWith("원") })
        }

        assertEquals(
            listOf(
                CapturedProduct("워시드 백팩, 올리브 그레이", "브라운야드", null, null),
                CapturedProduct("컷 오프 하프 슬리브, 카키", "브라운야드", null, null),
                CapturedProduct("레귤러 데님, 라이트 블루", "브라운야드", null, null)
            ),
            policy.parse(hidden).drop(3)
        )
    }

    @Test
    fun `무신사가 줄인 상품명은 점을 어떻게 읽어도 점 세 개로 끝난다`() {
        listOf("(C.", "(C..", "(C...", "(C…", "(C.…", "(C. ..").forEach { tail ->
            assertEquals("Flannel Wool Architect Pants (C...", likedName("Architect Pants $tail", right = 744))
        }
    }

    @Test
    fun `칸을 채우지 않은 줄 끝의 마침표는 원래 이름으로 둔다`() {
        assertEquals("Flannel Wool Pants No.", likedName("Pants No.", right = 600))
    }

    @Test
    fun `점이 없으면 칸을 채운 이름에도 점을 붙이지 않는다`() {
        assertEquals("Flannel Wool HM00509KT1016 5", likedName("HM00509KT1016 5", right = 744))
    }

    @Test
    fun `목록에서 할인율과 금액을 따로 읽어도 합친다`() {
        val split = LikedListCaptures.withAdHeader.let { text ->
            text.copy(
                lines = text.lines.filterNot { it.text == "30% 208,600원" } +
                    RecognizedLine("208,600원", 915, 1560, 1100, 1598) + RecognizedLine("30%", 825, 1562, 903, 1596)
            )
        }

        assertEquals(product("레더 슬라이드, 블랙", 208_600, 30), policy.parse(split).last())
    }

    @Test
    fun `상품이 하나도 없는 좋아요 목록은 비어 있다`() {
        val empty = LikedListCaptures.twoRows.let { text -> text.copy(lines = text.lines.filter { it.top < 420 }) }

        assertTrue(policy.parse(empty).isEmpty())
    }

    @Test
    fun `아래가 잘린 상품은 읽은 상품명을 남기되 일부로 표시한다`() {
        val products = policy.parse(CutLikedListCaptures.bottomCut)

        assertEquals(
            listOf(
                product("워시드 백팩, 올리브 그레이", 198_000),
                product("컷 오프 하프 슬리브, 카키", 58_000),
                product("레귤러 데님, 라이트 블루", 258_000),
                product("컷 오프 래글런 롱 슬리브, 레드", 78_000),
                product("울 투턱 트라우저, 차콜", 278_000),
                product("스테디 셔츠, 차콜", 198_000),
                CapturedProduct("빈티지 코든 블루종, 네", "브라운야드", null, null, isNamePartial = true),
                CapturedProduct("핸드메이드 하프 코트,", "브라운야드", null, null, isNamePartial = true),
                CapturedProduct("스웨이드 스퀘어 백, 차", "브라운야드", null, null, isNamePartial = true)
            ),
            products
        )
        assertTrue(products.takeLast(3).all { it.isInputRequired })
    }

    @Test
    fun `상품명 한 줄이나 가격을 놓쳐도 한 상품으로 묶는다`() {
        assertEquals(
            listOf(
                CapturedProduct(null, null, 78_000, null),
                CapturedProduct(null, null, 278_000, null),
                CapturedProduct(null, null, 198_000, null),
                product("빈티지 코튼 블루종, 네이비", 243_600, 30),
                product("핸드메이드 하프 코트, 블랙", 398_000),
                product("스웨이드 스퀘어 백, 차콜", 398_000),
                product("C-2 스웨터, 블랙", 138_600, 30),
                CapturedProduct("레더 카 코트, 블랙", "브라운야드", null, null),
                CapturedProduct("레더 U팁 더비 슈즈, 블", "브라운야드", 458_000, null, isNamePartial = true)
            ),
            policy.parse(CutLikedListCaptures.topCut)
        )
    }

    @Test
    fun `카테고리 줄을 잘린 상품의 브랜드로 읽지 않는다`() {
        // "U팁더비"는 OCR이 띄어쓰기를 놓친 그대로다.
        assertEquals(
            listOf(
                CapturedProduct(null, null, 243_600, 30),
                CapturedProduct(null, null, 398_000, null),
                CapturedProduct(null, null, 398_000, null),
                product("C-2 스웨터, 블랙", 138_600, 30),
                product("레더 카 코트, 블랙", 980_000),
                product("레더 U팁더비 슈즈, 블랙", 458_000),
                CapturedProduct("5P 스트레이트 데님, 블", "브라운야드", 218_000, null, isNamePartial = true)
            ),
            policy.parse(CutLikedListCaptures.topCutWithCategories)
        )
    }

    @Test
    fun `한 캡처에 같은 상품이 두 번 나오면 합치지 않고 그대로 돌려준다`() {
        val repeated = LikedListCaptures.twoRows.let { text ->
            val firstCell = text.lines.filter { it.left < 393 && it.top in 1_000..2_200 && it.bottom < 2_200 }

            text.copy(lines = text.lines + firstCell.map { it.copy(top = it.top + 3_000, bottom = it.bottom + 3_000) })
        }
        val products = policy.parse(repeated)

        assertTrue(products.groupingBy { it }.eachCount().containsValue(2))
    }

    @Test
    fun `사진 위의 할인 배지를 브랜드로 읽지 않는다`() {
        // "아들리에"와 "Standard f"는 OCR이 읽은 그대로다. 화면에는 "아틀리에", "Standard fl..."이다.
        assertEquals(
            listOf(
                product("[AW] Santiago Slacks Standard f...", 178_000, brand = "어나더 오피스"),
                product("울 솔로텍스 멀티 플리 티드 팬츠 (CHARCO...", 138_600, 30, brand = "아들리에 델디오"),
                product("[AW] Santiago Slacks flexible 30L...", 178_000, brand = "어나더 오피스")
            ),
            policy.parse(EllipsisLikedListCaptures.withBadge)
        )
        assertEquals(
            listOf(
                product("SUMMER WOOL CLASSIC TROUSE...", 193_680, 28, brand = "비헤비어"),
                product("Flannel Wool Architect Pants (C...", 238_000, brand = "와기"),
                CapturedProduct("칠랙스 폭스 후드 티셔", "메종 키츠네", 117_000, 73, isNamePartial = true)
            ),
            policy.parse(EllipsisLikedListCaptures.withMissedLine)
        )
    }

    @Test
    fun `브랜드가 기울게 읽혀도 묶고 정보가 같은 두 상품을 합치지 않는다`() {
        val shoes = product("[피로 PICK [EXTRALIGHT] 실...", 186_480, 28, brand = "야세")

        assertEquals(
            listOf(product("Vintage Work Trousers (Vintage...", 198_000, brand = "와기"), shoes, shoes),
            policy.parse(BadgedLikedListCaptures.withTiltedBrand)
        )
    }

    @Test
    fun `상품명 첫 줄을 놓치면 다시 읽어 앞에 붙인다`() {
        val text = BadgedLikedListCaptures.withMissedFirstLine
        val area = policy.findMissedLines(text).single()
        val reread = policy.parse(text, mapOf(area to RereadLine("[CATCHBALL]", isShortened = false)))

        assertEquals(
            listOf(
                product("서프라이더 폴리에스터 -코요테 / MS08-00...", 89_990, 30, brand = "말리부 샌들"),
                product("[CATCHBALL] CRS- 04 스웨이드 슬...", 119_000, brand = "맨온더분"),
                product("스피드캣 프리미엄 - 그레이:매트실버 / 403...", 159_000, brand = "푸마")
            ),
            reread
        )
        assertEquals(
            CapturedProduct("CRS- 04 스웨이드 슬...", "맨온더분", 119_000, null, isNamePartial = true),
            policy.parse(text)[1]
        )
    }

    @Test
    fun `가격 끝에 물결표가 있어도 읽고 배지와 안내 문구는 뺀다`() {
        assertEquals(
            listOf(
                product("스피드캣 헤어리 스웨이드-초콜렛:블랙 / 40...", 139_000, brand = "푸마"),
                product("푸마 아반티 LS - 비터 초콜릿: 그라놀라 / 4...", 74_550, 50, brand = "푸마"),
                product("벨라 UT 클래식 - 초콜릿 브라운:알파인 스...", 59_640, 50, brand = "푸마"),
                product("[AW] Santiago Slacks Standard f...", 178_000, brand = "어나더 오피스"),
                product("울 솔로텍스 멀티 플리 티드 팬츠 (CHARC0...", 158_400, 20, brand = "아틀리에 델디오"),
                product("[AW] Santiago Slacks flexible 3OL...", 178_000, brand = "어나더 오피스")
            ),
            policy.parse(BadgedLikedListCaptures.withPriceRange)
        )
    }
}
