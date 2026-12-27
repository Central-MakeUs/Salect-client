package com.salect.salect.konsist

import kotlin.test.Test

/** 모듈과 계층 경계 (2, 3, 6, 7, 16장) */
class ArchitectureRuleTest {
    @Test
    fun `도메인은 data 계층을 참조하지 않는다`() = assertNoViolations(
        "6장: domain에서 data를 import하지 않는다.",
        sharedFiles.inLayer("domain").importing("$ROOT_PACKAGE.data")
    )

    @Test
    fun `화면과 ViewModel은 data 계층을 참조하지 않는다`() = assertNoViolations(
        "2장: composeApp에서 data 구현은 의존성을 조립하는 di 패키지에서만 참조한다.",
        composeFiles.filterNot { it.isIn("di") }.importing("$ROOT_PACKAGE.data")
    )

    @Test
    fun `shared는 UI 프레임워크에 의존하지 않는다`() = assertNoViolations(
        "2장: shared에서 Compose와 paging-compose를 쓰지 않는다.",
        sharedFiles.importing("androidx.compose", "androidx.paging.compose", "org.jetbrains.compose")
    )

    @Test
    fun `ViewModel은 shared에 두지 않는다`() = assertNoViolations(
        "2장: Kotlin ViewModel은 composeApp에 둔다.",
        sharedFiles.allClasses().filter { it.name.endsWith("ViewModel") }.map { it.location }
    )

    @Test
    fun `네트워크와 DB 라이브러리는 data 계층에서만 쓴다`() = assertNoViolations(
        "7, 16장: 백엔드 SDK, HTTP 클라이언트, DB 타입을 data 밖으로 노출하지 않는다.",
        allFiles.filterNot { it.isIn("data") || it.isIn("di") }.importing(
            "io.ktor", "retrofit2", "okhttp3", "io.github.jan", "com.google.firebase.firestore",
            "com.google.firebase.database", "androidx.room", "app.cash.sqldelight"
        )
    )

    @Test
    fun `화면은 네비게이션 객체를 직접 다루지 않는다`() = assertNoViolations(
        "3-2장: androidx.navigation은 presentation.navigation에서만 쓰고, 화면은 NavigationAction을 호출한다.",
        composeFiles.inLayer("presentation")
            .filterNot { it.isIn("presentation.navigation") }
            .importing("androidx.navigation")
    )

    @Test
    fun `ML Kit은 OCR 구현 파일에서만 쓴다`() = assertNoViolations(
        "7-1장: ML Kit import는 이름에 Ocr 또는 TextRecognizer가 들어간 파일에만 둔다.",
        allFiles.filterNot { it.fileName.contains(Regex("Ocr|OCR|TextRecognizer")) }.importing("com.google.mlkit")
    )

    @Test
    fun `UseCase는 다른 UseCase를 호출하지 않는다`() = assertNoViolations(
        "6장: UseCase는 Repository와 Policy로 구성한다.",
        sharedFiles.allClasses().filter { it.name.endsWith("UseCase") }.flatMap { useCase ->
            Regex("\\b\\w+UseCase\\b").findAll(useCase.text.withoutComments())
                .map { it.value }
                .filter { it != useCase.name && it.first().isUpperCase() }
                .map { "${useCase.location}: $it" }
                .toList()
        }
    )

    @Test
    fun `도메인 계산은 현재 시각과 난수를 직접 읽지 않는다`() = assertNoViolations(
        "6-1, 6-2장: 현재 시각은 인자로 받고, 같은 입력에는 같은 결과를 낸다.",
        sharedFiles.inLayer("domain").matching(
            Regex("Clock\\.System|currentTimeMillis\\(|\\b(?:LocalDate|LocalDateTime|Instant)\\.now\\(|\\bRandom\\b")
        )
    )
}
