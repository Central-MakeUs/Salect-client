package com.salect.salect.domain.policy

import com.salect.salect.domain.model.CaptureArea
import com.salect.salect.domain.model.RereadLine

/** 같은 줄을 여러 번 읽은 [RereadLine] 후보에서 믿을 결과를 정한다. 추측하지 않고 여러 번 똑같이 읽힌 것만 쓴다. */
class RereadLinePolicy {
    /** 한글을 "*"나 "|"로, 숫자 0을 알파벳 O로 잘못 읽은 흔적이 없는지. 여러 번 똑같이 틀릴 수 있어 따로 본다. */
    private fun isTrustworthy(text: String): Boolean =
        (text.first().isLetterOrDigit() || text.first() in OPENING_BRACKETS) && !MISREAD.containsMatchIn(text)

    /** 줄 전체를 못 읽었을 때 "..."만 확인할 오른쪽 부분. 짧은 글자는 더 잘 읽힌다. */
    fun tailOf(area: CaptureArea): CaptureArea =
        area.copy(left = area.left + ((area.right - area.left) * TAIL_START_RATIO).toInt())

    /** 글자와 "..." 모두 절반을 넘게 같을 때만 받아들인다. 한 번만 읽힌 글자는 쓰지 않는다. */
    fun decide(candidates: List<String>): RereadLine {
        val lines = candidates.map { it.trim() }.filter { it.isNotEmpty() }
        val texts = lines.map { it.replace(TAIL_DOTS, "") }.filter { it.isNotEmpty() }
        val agreed = texts.groupingBy { it }.eachCount().maxByOrNull { it.value }
            ?.takeIf { it.value >= MIN_AGREED_COUNT && it.value * 2 > texts.size }?.key

        return RereadLine(
            text = agreed?.takeIf(::isTrustworthy),
            isShortened = lines.count { TAIL_DOTS.containsMatchIn(it) } * 2 > lines.size
        )
    }

    private companion object {
        const val MIN_AGREED_COUNT = 2

        const val OPENING_BRACKETS = "(["

        const val TAIL_START_RATIO = 0.4

        val MISREAD = Regex("[*|]|O[0-9]|[0-9]O")

        val TAIL_DOTS = Regex("[.…][.… ]*$")
    }
}
