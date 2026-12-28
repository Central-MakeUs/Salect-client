package com.salect.salect.konsist

import com.lemonappdev.konsist.api.declaration.KoFileDeclaration
import com.lemonappdev.konsist.api.provider.KoLocationProvider
import com.lemonappdev.konsist.api.provider.KoNameProvider
import kotlin.test.Test

/** 이름과 위치 (4, 5, 6장) */
class NamingRuleTest {
    private fun assertPlacement(suffix: String, layer: String) {
        val misplaced = allFiles.filterNot { it.isIn(layer) }
            .flatMap { it.topLevelTypes() }
            .filter { (it as KoNameProvider).name.endsWith(suffix) }
        val misnamed = allFiles.filter { it.isIn(layer) }
            .flatMap { it.topLevelTypes() }
            .filterNot { (it as KoNameProvider).name.endsWith(suffix) }

        assertNoViolations(
            "4, 5장: *$suffix 는 $layer 패키지에 두고, 그 패키지의 타입 이름은 $suffix 로 끝낸다.",
            (misplaced + misnamed).map { it.location }
        )
    }

    @Test
    fun `UseCase 이름과 위치`() = assertPlacement("UseCase", "domain.usecase")

    @Test
    fun `Policy 이름과 위치`() = assertPlacement("Policy", "domain.policy")

    @Test
    fun `Repository 인터페이스 이름과 위치`() = assertPlacement("Repository", "domain.repository")

    @Test
    fun `Repository 구현체 이름과 위치`() = assertPlacement("RepositoryImpl", "data.repository")

    @Test
    fun `PagingSource 이름과 위치`() = assertPlacement("PagingSource", "data.paging")

    @Test
    fun `Repository는 인터페이스이고 구현체는 이를 구현한다`() = assertNoViolations(
        "5장: Repository는 인터페이스로 선언하고, 구현체 이름은 인터페이스명 + Impl로 짓는다.",
        sharedFiles.inLayer("domain.repository").flatMap { it.classes() }.map { it.location } +
            sharedFiles.inLayer("data.repository").flatMap { it.classes() }
                .filterNot { impl -> impl.parents().any { it.name == impl.name.removeSuffix("Impl") } }
                .map { it.location }
    )

    @Test
    fun `외부 응답 모델은 Dto로 끝나고 data_remote에 둔다`() = assertNoViolations(
        "5, 7장: @Serializable 응답 모델은 *Dto로 짓고 data.remote에 둔다.",
        sharedFiles.allClasses()
            .filter { it.name.endsWith("Dto") || (it.containingFile.isIn("data.remote") && it.hasAnnotationWithName("Serializable")) }
            .filterNot { it.name.endsWith("Dto") && it.containingFile.isIn("data.remote") }
            .map { it.location }
    )

    @Test
    fun `파일에는 공개 타입 하나만 두고 이름을 맞춘다`() = assertNoViolations(
        "4장: public 타입은 파일당 1개, 파일명은 타입명과 같게 한다.",
        allFiles.flatMap { file ->
            val types = file.topLevelTypes().map { (it as KoNameProvider).name }
            // Platform.android.kt 같은 expect/actual 파일은 구현 타입 이름이 파일명과 다르다.
            val isPlatformFile = file.fileName.removeSuffix(".kt").contains('.')

            when {
                types.size > 1 -> listOf("${file.projectPath}: ${types.joinToString()}")
                types.size == 1 && !isPlatformFile && types.single() != file.name ->
                    listOf("${file.projectPath}: ${types.single()}")
                else -> emptyList()
            }
        }
    )

    @Test
    fun `매퍼와 확장 함수는 전용 파일에 둔다`() = assertNoViolations(
        "4장: 공개 확장 함수는 *Mapper.kt 또는 *Extensions.kt에 둔다.",
        allFiles.filterNot { it.name.endsWith("Mapper") || it.name.endsWith("Extensions") || it.isIn("bridge") }
            .flatMap { it.functions(includeNested = false, includeLocal = false) }
            .filter { it.hasReceiverType() && !it.hasPrivateModifier && !it.hasAnnotationWithName("Composable") }
            .map { it.location }
    )

    @Test
    fun `Boolean은 is has can으로 시작한다`() = assertNoViolations(
        "5장: Boolean 이름은 is/has/can으로 시작한다.",
        allFiles.matching(
            Regex("(?<!override )\\b(?:val|var) (?!_?(?:is|has|can)[A-Z])\\w+(?:: Boolean\\b| = (?:true|false)\\b)")
        )
    )

    @Test
    fun `공통 컴포넌트는 Salect로 시작한다`() = assertNoViolations(
        "5장: component 패키지의 공개 Composable은 Salect + 역할로 이름 짓는다.",
        composeFiles.inLayer("presentation.component")
            .flatMap { it.functions(includeNested = false, includeLocal = false) }
            .filter { it.hasAnnotationWithName("Composable") && !it.hasPrivateModifier }
            .filterNot { it.name.startsWith("Salect") || it.name.first().isLowerCase() }
            .map { "${it.location}: ${it.name}" }
    )

    private fun KoFileDeclaration.topLevelTypes(): List<KoLocationProvider> =
        classes(includeNested = false).filterNot { it.hasPrivateModifier } +
            interfaces(includeNested = false).filterNot { it.hasPrivateModifier } +
            objects(includeNested = false).filterNot { it.hasPrivateModifier }
}
