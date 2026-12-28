package com.salect.salect.konsist

import com.lemonappdev.konsist.api.Konsist
import com.lemonappdev.konsist.api.declaration.KoClassDeclaration
import com.lemonappdev.konsist.api.declaration.KoFileDeclaration
import com.lemonappdev.konsist.api.declaration.KoFunctionDeclaration
import java.io.File
import kotlin.test.fail

const val ROOT_PACKAGE = "com.salect.salect"

// KMP 템플릿 샘플. 첫 화면을 만들며 파일을 지울 때 이 목록도 지운다(2장).
private val templateFiles = setOf("App.kt", "Greeting.kt", "GreetingViewModel.kt")

val projectRoot = File(Konsist.projectRootPath)

private fun productionFiles(module: String): List<KoFileDeclaration> =
    Konsist.scopeFromDirectory("$module/src")
        .files
        .filterNot { it.projectPath.contains(Regex("/src/\\w*Test/")) }
        .filterNot { it.path.substringAfterLast('/') in templateFiles }

val sharedFiles: List<KoFileDeclaration> by lazy { productionFiles("shared") }

val composeFiles: List<KoFileDeclaration> by lazy { productionFiles("composeApp") }

val allFiles: List<KoFileDeclaration> by lazy { sharedFiles + composeFiles }

val KoFileDeclaration.packageName: String
    get() = packagee?.name.orEmpty()

val KoFileDeclaration.fileName: String
    get() = path.substringAfterLast('/')

fun KoFileDeclaration.isIn(layer: String): Boolean =
    packageName == "$ROOT_PACKAGE.$layer" || packageName.startsWith("$ROOT_PACKAGE.$layer.")

fun List<KoFileDeclaration>.inLayer(layer: String): List<KoFileDeclaration> = filter { it.isIn(layer) }

fun List<KoFileDeclaration>.allClasses(): List<KoClassDeclaration> = flatMap { it.classes(includeNested = true) }

fun List<KoFileDeclaration>.allFunctions(): List<KoFunctionDeclaration> =
    flatMap { it.functions(includeNested = true, includeLocal = false) }

// 주석과 문자열에 적힌 코드는 검사하지 않는다.
fun String.withoutComments(): String =
    replace(Regex("\"\"\".*?\"\"\"", RegexOption.DOT_MATCHES_ALL), "\"\"")
        .replace(Regex("\"(?:\\\\.|[^\"\\\\\\n])*\""), "\"\"")
        .replace(Regex("/\\*.*?\\*/", RegexOption.DOT_MATCHES_ALL), "")
        .replace(Regex("//[^\\n]*"), "")

fun List<KoFileDeclaration>.importing(vararg prefixes: String): List<String> = flatMap { file ->
    file.imports
        .filter { import -> prefixes.any { import.name == it || import.name.startsWith("$it.") } }
        .map { "${file.projectPath}: import ${it.name}" }
}

fun List<KoFileDeclaration>.matching(regex: Regex): List<String> = flatMap { file ->
    regex.findAll(file.text.withoutComments()).map { "${file.projectPath}: ${it.value.trim()}" }.toList()
}

fun assertNoViolations(rule: String, violations: List<String>) {
    if (violations.isNotEmpty()) {
        fail("$rule\n" + violations.distinct().joinToString("\n") { "  - $it" })
    }
}
