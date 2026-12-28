package com.salect.salect.konsist

import kotlin.test.Test

/** UseCase, 도메인 모델, 금액, 예외, 페이징 (6, 7, 10장) */
class DomainRuleTest {
    @Test
    fun `UseCase는 invoke만 공개한다`() = assertNoViolations(
        "6장: UseCase의 공개 함수는 operator fun invoke 하나다.",
        sharedFiles.allClasses().filter { it.name.endsWith("UseCase") }.flatMap { useCase ->
            val public = useCase.functions(includeNested = false, includeLocal = false)
                .filterNot { it.hasPrivateModifier }

            if (public.size == 1 && public.single().name == "invoke" && public.single().hasOperatorModifier) {
                emptyList()
            } else {
                listOf(useCase.location)
            }
        }
    )

    @Test
    fun `도메인 모델은 불변이다`() = assertNoViolations(
        "6, 16장: domain.model에는 var와 Mutable 컬렉션을 두지 않는다.",
        sharedFiles.inLayer("domain.model").matching(Regex("\\bvar \\w+|\\bMutable(?:List|Set|Map)\\b"))
    )

    @Test
    fun `금액은 Long으로 다룬다`() = assertNoViolations(
        "6-1장: 가격과 금액, 예산은 Double/Float/Int가 아니라 원 단위 Long으로 선언한다.",
        allFiles.matching(Regex("\\b\\w*(?:[pP]rice|[aA]mount|[bB]udget): (?:Double|Float|Int)\\b"))
    )

    @Test
    fun `코루틴 취소를 삼키지 않는다`() = assertNoViolations(
        "10장: runCatching을 쓰지 않고, Exception/Throwable을 잡는 suspend 함수는 CancellationException을 다시 던진다.",
        allFiles.matching(Regex("\\brunCatching\\b")) +
            allFiles.allFunctions()
                .filter { it.hasSuspendModifier }
                .filter { function ->
                    val text = function.text.withoutComments()

                    text.contains(Regex("catch \\(\\w+: (?:Exception|Throwable)\\)")) &&
                        !text.contains("CancellationException") && !text.contains("ensureActive()")
                }
                .map { it.location }
    )

    @Test
    fun `cachedIn은 ViewModel과 iOS 브리지에서만 부른다`() = assertNoViolations(
        "10-1장: Repository와 UseCase는 cachedIn을 호출하지 않는다.",
        sharedFiles.filterNot { it.isIn("bridge") }.matching(Regex("\\.cachedIn\\("))
    )

    @Test
    fun `PagingConfig는 placeholder를 끈다`() = assertNoViolations(
        "10-1장: PagingConfig에 enablePlaceholders = false를 지정한다.",
        allFiles.filter { it.text.withoutComments().contains("PagingConfig(") }
            .filterNot { it.text.withoutComments().contains(Regex("enablePlaceholders\\s*=\\s*false")) }
            .map { it.projectPath }
    )
}
