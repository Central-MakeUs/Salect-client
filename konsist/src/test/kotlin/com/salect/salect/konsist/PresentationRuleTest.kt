package com.salect.salect.konsist

import kotlin.test.Test

/** ViewModel과 화면 (8, 10, 12장) */
class PresentationRuleTest {
    private val viewModels = composeFiles.allClasses().filter { it.name.endsWith("ViewModel") }

    private val contentScreens = composeFiles.allFunctions()
        .filter { it.name.endsWith("ContentScreen") && it.hasAnnotationWithName("Composable") }

    @Test
    fun `ViewModel을 상속한 클래스는 ViewModel로 끝난다`() = assertNoViolations(
        "5장: 화면명 + ViewModel로 이름 짓는다.",
        composeFiles.allClasses()
            .filter { type -> type.parents().any { it.name == "ViewModel" } && !type.name.endsWith("ViewModel") }
            .map { it.location }
    )

    @Test
    fun `ViewModel은 uiState event onAction만 공개한다`() = assertNoViolations(
        "8, 16장: 나머지 멤버는 private으로 선언한다.",
        viewModels.flatMap { viewModel ->
            val properties = viewModel.properties(includeNested = false)
                .filterNot { it.hasPrivateModifier || it.name in setOf("uiState", "event") }
                .map { "${it.location}: ${it.name}" }
            val functions = viewModel.functions(includeNested = false, includeLocal = false)
                .filterNot { it.hasPrivateModifier || it.hasOverrideModifier || it.name == "onAction" }
                .map { "${it.location}: ${it.name}" }

            properties + functions
        }
    )

    @Test
    fun `uiState는 StateFlow event는 SharedFlow로 공개한다`() = assertNoViolations(
        "8장: Mutable 타입을 노출하지 않도록 타입을 명시한다.",
        viewModels.flatMap { it.properties(includeNested = false) }
            .filter {
                (it.name == "uiState" && it.type?.text?.startsWith("StateFlow<") != true) ||
                    (it.name == "event" && it.type?.text?.startsWith("SharedFlow<") != true)
            }
            .map { "${it.location}: ${it.name}" }
    )

    @Test
    fun `event는 다시 소비되지 않는다`() = assertNoViolations(
        "8, 16장: MutableSharedFlow의 replay는 0으로 둔다.",
        composeFiles.matching(Regex("MutableSharedFlow(?:<[^(]*>)?\\(\\s*(?:replay\\s*=\\s*)?[1-9]\\d*"))
    )

    @Test
    fun `ViewModel 코루틴은 viewModelScope에서 실행한다`() = assertNoViolations(
        "10장: ViewModel에서 GlobalScope나 별도 CoroutineScope를 만들지 않는다.",
        viewModels.map { it.containingFile }.matching(Regex("\\bGlobalScope\\b|\\bCoroutineScope\\("))
    )

    @Test
    fun `페이징 ViewModel은 cachedIn을 부른다`() = assertNoViolations(
        "10-1장: PagingData를 cachedIn(viewModelScope)으로 캐시한다.",
        viewModels.filter { it.text.withoutComments().contains("pagingData") }
            .filterNot { it.text.contains("cachedIn(viewModelScope)") }
            .map { it.location }
    )

    @Test
    fun `페이징 UiState는 로딩과 오류를 중복해서 두지 않는다`() = assertNoViolations(
        "10-1장: 목록의 로딩/실패는 loadState로 판단한다.",
        composeFiles.allClasses().filter { it.name.endsWith("UiState") }
            .filter { state ->
                val names = state.primaryConstructor?.parameters.orEmpty().map { it.name }

                "pagingData" in names && ("isLoading" in names || "error" in names)
            }
            .map { it.location }
    )

    @Test
    fun `콘텐츠 화면은 private 또는 internal이다`() = assertNoViolations(
        "12-2장: *ContentScreen은 private을 기본으로 한다.",
        contentScreens.filterNot { it.hasPrivateModifier || it.hasInternalModifier }.map { it.location }
    )

    @Test
    fun `콘텐츠 화면은 ViewModel을 참조하지 않는다`() = assertNoViolations(
        "12-2장: *ContentScreen은 uiState와 onAction을 받는다.",
        contentScreens.filter { it.text.withoutComments().contains(Regex("\\b\\w+ViewModel\\b|\\bviewModel\\b")) }
            .map { it.location }
    )

    @Test
    fun `콘텐츠 화면은 시트와 다이얼로그를 두지 않는다`() = assertNoViolations(
        "12-2장: 시트와 다이얼로그는 컨테이너가 소유한다.",
        contentScreens.filter {
            it.text.withoutComments().contains(Regex("\\b(?:AlertDialog|BasicAlertDialog|Dialog|ModalBottomSheet|Popup)\\s*[({]"))
        }.map { it.location }
    )

    @Test
    fun `색상은 SalectColors 토큰으로 쓴다`() = assertNoViolations(
        "12-3장: theme 패키지 밖에서 Color(...)를 만들지 않는다. 브랜드 색상은 이유를 적고 theme에 둔다.",
        composeFiles.filterNot { it.isIn("presentation.theme") }
            .matching(Regex("(?<!\\w)Color\\(\\s*(?:0x|red\\b|\\d)[^)]*\\)?"))
    )

    @Test
    fun `목록 key로 인덱스를 쓰지 않는다`() = assertNoViolations(
        "10-1장: 고유하고 변하지 않는 id를 key로 쓴다.",
        composeFiles.matching(Regex("\\bkey = \\{\\s*(\\w+)(?:\\s*,\\s*\\w+)?\\s*->\\s*\\1\\s*\\}|\\bkey = \\{\\s*index\\b[^}]*\\}"))
    )

    @Test
    fun `페이지 번호와 커서를 화면에서 관리하지 않는다`() = assertNoViolations(
        "10-1, 16장: 커서는 PagingSource가 nextKey로 바꾼다.",
        composeFiles.inLayer("presentation")
            .matching(Regex("\\b(?:val|var) (?:_?nextCursor|cursor|pageNumber|nextPage|isLastPage)\\b"))
    )
}
