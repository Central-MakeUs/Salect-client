package com.salect.salect.domain.policy

/** 같은 줄을 여러 번 읽은 후보에서 믿을 결과를 정한다. 추측하지 않고 여러 번 똑같이 읽힌 것만 쓴다. */
class RereadLinePolicy {
    /** 한글을 "*"나 "|"로 잘못 읽은 흔적이 없는지. "12OZ"처럼 맞는 이름도 있어 O와 0이 섞인 글자는 그대로 쓴다. */
    private fun isTrustworthy(text: String): Boolean =
        (text.first().isLetterOrDigit() || text.first() in OPENING_BRACKETS) && text.none { it in MISREAD_SYMBOLS }

    /** 글자와 "..." 모두 절반을 넘게 같을 때만 받아들인다. 믿을 글자가 없으면 null이다. */
    fun decide(candidates: List<String>): String? {
        val lines = candidates.map { it.trim() }.filter { it.isNotEmpty() }
        val texts = lines.map { it.replace(TAIL_DOTS, "") }.filter { it.isNotEmpty() }
        val agreed = texts.groupingBy { it }.eachCount().maxByOrNull { it.value }
            ?.takeIf { it.value >= MIN_AGREED_COUNT && it.value * 2 > texts.size }?.key
        val isShortened = lines.count { TAIL_DOTS.containsMatchIn(it) } * 2 > lines.size

        return agreed?.takeIf(::isTrustworthy)?.let { if (isShortened) it + ELLIPSIS else it }
    }

    private companion object {
        const val MIN_AGREED_COUNT = 2

        const val OPENING_BRACKETS = "(["

        const val MISREAD_SYMBOLS = "*|"

        const val ELLIPSIS = "..."

        val TAIL_DOTS = Regex("[.…][.… ]*$")
    }
}
