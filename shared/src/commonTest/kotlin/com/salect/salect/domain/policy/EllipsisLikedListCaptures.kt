package com.salect.salect.domain.policy

import com.salect.salect.domain.model.RecognizedLine
import com.salect.salect.domain.model.RecognizedText

/** 상품명이 "..."로 줄어든 좋아요 목록(1179x2556)을 iPhone 15에서 ML Kit으로 읽은 결과 그대로다. */
object EllipsisLikedListCaptures {
    /** 둘째 상품 사진에 "결산 빅세일" 배지가 있다. */
    val withBadge = RecognizedText(
        lines = listOf(
            RecognizedLine("9:38", 161, 66, 268, 107),
            RecognizedLine("좋아요 최근 본", 49, 231, 345, 276),
            RecognizedLine("상품 28", 49, 379, 170, 412),
            RecognizedLine("브랜드 12", 222, 379, 369, 411),
            RecognizedLine("스냅 이", 421, 379, 517, 412),
            RecognizedLine("내폴더 1", 571, 377, 691, 415),
            RecognizedLine("전체", 43, 508, 105, 542),
            RecognizedLine("신발", 148, 508, 211, 541),
            RecognizedLine("0 세일 중", 65, 627, 240, 669),
            RecognizedLine("좋아요한 상품의 할인 정보를 알려드릴게요", 85, 793, 723, 827),
            RecognizedLine("알림 받기", 106, 884, 244, 921),
            RecognizedLine("상의", 251, 508, 311, 541),
            RecognizedLine("아우터", 356, 508, 449, 541),
            RecognizedLine("바지", 495, 508, 553, 541),
            RecognizedLine("가방", 598, 508, 658, 541),
            RecognizedLine("판매 중 상품만 보기", 352, 631, 644, 664),
            RecognizedLine("유즈드", 701, 506, 797, 542),
            RecognizedLine("담은순 v", 990, 631, 1119, 664),
            RecognizedLine("결산 빅세일", 431, 1428, 576, 1456),
            RecognizedLine("아들리에 델디오", 430, 1533, 634, 1561),
            RecognizedLine("울 솔로텍스 멀티 플리", 430, 1590, 731, 1621),
            RecognizedLine("티드 팬츠 (CHARCO.…", 431, 1636, 759, 1678),
            RecognizedLine("30% 138,600원", 432, 1704, 701, 1742),
            RecognizedLine("어나더 오피스", 38, 1533, 213, 1561),
            RecognizedLine("[AW] Santiago", 39, 1591, 263, 1628),
            RecognizedLine("Slacks Standard f..", 38, 1643, 349, 1670),
            RecognizedLine("178,000원", 38, 1704, 213, 1742),
            RecognizedLine("단독", 50, 1848, 102, 1873),
            RecognizedLine("좋아요 한 상품과 유사한 상품", 50, 2043, 654, 2090),
            RecognizedLine("어나더 오피스", 823, 1533, 997, 1561),
            RecognizedLine("[AW] Santiago", 826, 1592, 1049, 1626),
            RecognizedLine("Slacks flexible 30L..", 824, 1643, 1144, 1669),
            RecognizedLine("178,000원", 824, 1704, 999, 1742),
            RecognizedLine("94", 854, 1775, 899, 1798),
            RecognizedLine("단독", 836, 1848, 889, 1876),
            RecognizedLine("광고", 1074, 2052, 1128, 2079),
            RecognizedLine("(S)", 353, 2353, 430, 2402),
            RecognizedLine("스냅", 370, 2430, 417, 2455),
            RecognizedLine("브랜드", 170, 2429, 244, 2454),
            RecognizedLine("좋아요", 744, 2428, 819, 2457),
            RecognizedLine("마이", 952, 2428, 999, 2455),
            RecognizedLine("Jo", 944, 2347, 1006, 2454)
        ),
        imageWidth = 1179
    )

    /** 첫 상품 사진에 배지가 있고, 셋째 상품은 상품명 둘째 줄을 OCR이 놓쳤다. */
    val withMissedLine = RecognizedText(
        lines = listOf(
            RecognizedLine("9:38", 161, 66, 268, 107),
            RecognizedLine("좋아요 최근 본", 49, 230, 347, 278),
            RecognizedLine("상품 28", 49, 379, 170, 412),
            RecognizedLine("단독", 47, 460, 104, 487),
            RecognizedLine("브랜드 12", 222, 379, 369, 411),
            RecognizedLine("스냅 이", 421, 379, 517, 412),
            RecognizedLine("내폴더 1", 571, 377, 691, 414),
            RecognizedLine("난독", 837, 465, 889, 487),
            RecognizedLine("좋아요 한 상품과 유사한 상품", 49, 653, 658, 700),
            RecognizedLine("광고", 1073, 662, 1129, 691),
            RecognizedLine("인사일런스", 73, 1173, 213, 1201),
            RecognizedLine("[인사일런스 X 미...", 75, 1220, 356, 1262),
            RecognizedLine("55% 79,650원", 75, 1278, 321, 1315),
            RecognizedLine("셔터", 403, 1173, 455, 1201),
            RecognizedLine("CASHMERE BL..", 403, 1225, 687, 1257),
            RecognizedLine("88,000원", 404, 1278, 563, 1315),
            RecognizedLine("노이어", 732, 1172, 814, 1202),
            RecognizedLine("썸머울 원 턱와...", 715, 1220, 989, 1263),
            RecognizedLine("50% 72,500원", 735, 1278, 983, 1315),
            RecognizedLine("A+등급", 822, 1463, 920, 1495),
            RecognizedLine("누스미크", 1062, 1167, 1175, 1206),
            RecognizedLine("페페 스", 1063, 1222, 1171, 1259),
            RecognizedLine("25% 2", 1064, 1281, 1168, 1309),
            RecognizedLine("결산 빅세일", 38, 1841, 183, 1869),
            RecognizedLine("비헤비어", 38, 1946, 146, 1974),
            RecognizedLine("SUMMER WOOL", 38, 2006, 296, 2032),
            RecognizedLine("CLASSIC TROUSE.", 38, 2057, 334, 2082),
            RecognizedLine("28% 193,680원", 38, 2117, 307, 2155),
            RecognizedLine("와기", 429, 1945, 482, 1975),
            RecognizedLine("Flannel Wool", 431, 2002, 630, 2035),
            RecognizedLine("Architect Pants (C.", 430, 2056, 744, 2089),
            RecognizedLine("238,000원", 430, 2116, 615, 2157),
            RecognizedLine("메종 키츠네", 823, 1940, 964, 1978),
            RecognizedLine("칠랙스 폭스 후드 티셔", 823, 2000, 1125, 2038),
            RecognizedLine("73% 117,000원", 823, 2116, 1077, 2152),
            RecognizedLine("39", 862, 2188, 899, 2212),
            RecognizedLine("USED", 825, 2260, 904, 2283),
            RecognizedLine("최대 80% 할인 & 30% 쿠폰", 98, 2474, 536, 2508),
            RecognizedLine("A 여마 결사 비세의", 99, 2534, 402, 2555)
        ),
        imageWidth = 1179
    )
}
