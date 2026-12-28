package com.salect.salect.konsist

import com.lemonappdev.konsist.api.declaration.KoClassDeclaration
import com.lemonappdev.konsist.api.declaration.KoFunctionDeclaration
import com.lemonappdev.konsist.api.declaration.KoInitBlockDeclaration
import com.lemonappdev.konsist.api.declaration.KoPropertyDeclaration
import kotlin.test.Test

/** 코드 배치 (13장) */
class LayoutRuleTest {
    @Test
    fun `클래스 멤버는 프로퍼티 private 메서드 public 메서드 init 순서다`() = assertNoViolations(
        "13장: 프로퍼티 -> private 메서드 -> public 메서드 -> init",
        allFiles.allClasses().filter { type ->
            val ranks = type.memberRanks()

            ranks != ranks.sorted()
        }.map { it.location }
    )

    @Test
    fun `프로퍼티 사이를 한 줄 띄운다`() = assertNoViolations(
        "13장: _uiState와 uiState 같은 backing property 쌍만 붙여 쓴다.",
        allFiles.allClasses().flatMap { type ->
            type.properties(includeNested = false).zipWithNext()
                .filterNot { (first, second) -> first.name == "_${second.name}" }
                .filter { (first, second) ->
                    type.text.contains(Regex(Regex.escape(first.text) + "[ \\t]*\\n[ \\t]*" + Regex.escape(second.text)))
                }
                .map { (_, second) -> "${second.location}: ${second.name}" }
        }
    )

    private fun KoClassDeclaration.memberRanks(): List<Int> =
        declarations(includeNested = false, includeLocal = false).mapNotNull {
            when (it) {
                is KoPropertyDeclaration -> 0
                is KoFunctionDeclaration -> if (it.hasPrivateModifier) 1 else 2
                is KoInitBlockDeclaration -> 3
                else -> null
            }
        }
}
