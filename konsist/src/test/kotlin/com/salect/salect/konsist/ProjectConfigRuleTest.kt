package com.salect.salect.konsist

import kotlin.test.Test

/** 빌드 설정 (2, 10, 12장) */
class ProjectConfigRuleTest {
    private val xcodeProject = projectRoot.resolve("iosApp/iosApp.xcodeproj/project.pbxproj").readText()

    private fun isLower(version: String, minimum: String): Boolean {
        val actual = version.split('.').map { it.toIntOrNull() ?: 0 }
        val required = minimum.split('.').map { it.toInt() }
        val difference = required.indices.map { actual.getOrElse(it) { 0 } - required[it] }.firstOrNull { it != 0 }

        return (difference ?: 0) < 0
    }

    @Test
    fun `iOS 최소 버전은 15_5보다 낮지 않다`() = assertNoViolations(
        "12-4장: IPHONEOS_DEPLOYMENT_TARGET은 15.5 이상으로 둔다.",
        Regex("IPHONEOS_DEPLOYMENT_TARGET = ([\\d.]+);").findAll(xcodeProject)
            .map { it.groupValues[1] }
            .filter { isLower(it, "15.5") }
            .toList()
    )

    @Test
    fun `시뮬레이터에서 arm64를 제외하지 않는다`() = assertNoViolations(
        "12-4장: EXCLUDED_ARCHS[sdk=iphonesimulator*] = arm64를 넣지 않는다.",
        Regex("\"?EXCLUDED_ARCHS\\[sdk=iphonesimulator[^\\n]*arm64[^\\n]*").findAll(xcodeProject)
            .map { it.value }
            .toList()
    )

    @Test
    fun `Kotlin은 2_1_0보다 낮지 않다`() {
        val catalog = projectRoot.resolve("gradle/libs.versions.toml").readText()
        val kotlin = Regex("(?m)^kotlin = \"([\\d.]+)").find(catalog)?.groupValues?.get(1).orEmpty()

        assertNoViolations(
            "10-1장: 페이징 브리지가 Kotlin 2.1.0으로 빌드된다.",
            listOf(kotlin).filter { isLower(it, "2.1.0") }
        )
    }

    @Test
    fun `paging-compose는 shared에 넣지 않는다`() = assertNoViolations(
        "2장: paging-compose는 composeApp에만 둔다.",
        projectRoot.resolve("shared/build.gradle.kts").readLines()
            .filter { it.contains(Regex("paging[.-]compose")) }
            .map { "shared/build.gradle.kts: ${it.trim()}" }
    )
}
