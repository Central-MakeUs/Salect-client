package com.salect.salect.domain.policy

import com.salect.salect.domain.model.RecognizedLine
import com.salect.salect.domain.model.RecognizedText

/** 일부 상품이 화면 위아래에서 잘린 좋아요 목록(1179x2556)을 iPhone 15에서 ML Kit으로 읽은 결과 그대로다. */
object CutLikedListCaptures {
    /** 아래쪽 상품이 상품명 둘째 줄에서 잘렸다. */
    val bottomCut = RecognizedText(
        lines = listOf(
            RecognizedLine("좋아요 | 최근 본", 49, 225, 345, 278),
            RecognizedLine("상품 19", 49, 377, 163, 413),
            RecognizedLine("브랜드 12", 217, 378, 364, 413),
            RecognizedLine("스냅 이", 416, 379, 512, 412),
            RecognizedLine("내폴더 1", 567, 379, 685, 412),
            RecognizedLine("브라운야드", 37, 705, 175, 733),
            RecognizedLine("워시드 백팩, 올리브 그", 37, 762, 349, 797),
            RecognizedLine("레이", 38, 814, 93, 844),
            RecognizedLine("198,000원", 38, 876, 216, 914),
            RecognizedLine("O132", 39, 945, 127, 971),
            RecognizedLine("브라운야드", 430, 705, 570, 733),
            RecognizedLine("컷 오프 하프 슬리브, 카", 431, 763, 753, 797),
            RecognizedLine("키", 430, 813, 456, 844),
            RecognizedLine("58,000원", 431, 876, 592, 914),
            RecognizedLine("34", 432, 945, 507, 971),
            RecognizedLine("브라운야드", 823, 705, 961, 733),
            RecognizedLine("레귤러 데님, 라이트 블", 824, 762, 1134, 797),
            RecognizedLine("루", 822, 814, 852, 844),
            RecognizedLine("258,000원", 824, 876, 1007, 914),
            RecognizedLine("98", 825, 945, 899, 972),
            RecognizedLine("브라운야드", 37, 1568, 175, 1596),
            RecognizedLine("컷 오프 래글런 롱 슬리", 37, 1622, 347, 1658),
            RecognizedLine("브, 레드", 37, 1676, 143, 1711),
            RecognizedLine("78,000원", 37, 1738, 195, 1778),
            RecognizedLine("1974.5(6)", 38, 1805, 256, 1838),
            RecognizedLine("브라운야드", 429, 1567, 570, 1597),
            RecognizedLine("울 투턱 트라우저, 차콜", 430, 1625, 741, 1660),
            RecognizedLine("278,000원", 430, 1687, 612, 1727),
            RecognizedLine("38", 432, 1758, 505, 1783),
            RecognizedLine("브라운야드", 823, 1568, 960, 1596),
            RecognizedLine("스테디 셔츠, 차콜", 822, 1623, 1062, 1661),
            RecognizedLine("198,000원", 826, 1688, 1002, 1726),
            RecognizedLine("22", 863, 1759, 896, 1782),
            RecognizedLine("A", 129, 1975, 303, 2404),
            RecognizedLine("브라운야드", 37, 2431, 177, 2459),
            RecognizedLine("빈티지 코든 블루종, 네", 39, 2489, 347, 2523),
            RecognizedLine("브라운야드", 429, 2429, 570, 2461),
            RecognizedLine("핸드메이드 하프 코트,", 430, 2488, 732, 2522),
            RecognizedLine("브라운야드", 823, 2431, 959, 2459),
            RecognizedLine("스웨이드 스퀘어 백, 차", 823, 2489, 1136, 2523)
        ),
        imageWidth = 1179
    )

    /** 위쪽 상품은 브랜드가 잘렸고, "980,000원"과 "랙" 줄은 OCR이 놓쳤다. */
    val topCut = RecognizedText(
        lines = listOf(
            RecognizedLine("좋아요 최근 본", 49, 230, 345, 278),
            RecognizedLine("상품 19", 49, 379, 162, 412),
            RecognizedLine("브, 레드", 37, 474, 140, 508),
            RecognizedLine("78,000원", 37, 537, 195, 577),
            RecognizedLine("브랜드 12", 217, 377, 364, 414),
            RecognizedLine("스냅 0", 416, 377, 513, 412),
            RecognizedLine("내폴더 1", 567, 379, 685, 412),
            RecognizedLine("278,000원", 431, 486, 612, 526),
            RecognizedLine("38", 457, 557, 506, 582),
            RecognizedLine("198,000원", 825, 487, 1002, 525),
            RecognizedLine("22", 863, 557, 897, 582),
            RecognizedLine("브라운야드", 37, 1230, 175, 1258),
            RecognizedLine("빈티지 코튼 블루종, 네", 39, 1288, 348, 1322),
            RecognizedLine("이비", 39, 1339, 93, 1369),
            RecognizedLine("30% 243,600원", 38, 1401, 314, 1438),
            RecognizedLine("127", 38, 1470, 124, 1498),
            RecognizedLine("브라운야드", 429, 1229, 570, 1259),
            RecognizedLine("핸드메이드 하프 코트,", 430, 1288, 732, 1320),
            RecognizedLine("블랙", 430, 1337, 488, 1369),
            RecognizedLine("398,000원", 430, 1396, 613, 1438),
            RecognizedLine("브라운야드", 823, 1228, 958, 1260),
            RecognizedLine("스웨이드 스퀘어 백, 차", 823, 1287, 1135, 1322),
            RecognizedLine("콜", 822, 1339, 851, 1369),
            RecognizedLine("398,000원", 823, 1399, 1007, 1438),
            RecognizedLine("17", 824, 1470, 891, 1498),
            RecognizedLine("브라운야드", 37, 2093, 176, 2121),
            RecognizedLine("C-2 스웨터, 블랙", 38, 2150, 275, 2185),
            RecognizedLine("30% 138,600원", 38, 2213, 308, 2251),
            RecognizedLine("39", 38, 2280, 113, 2312),
            RecognizedLine("브라운야드", 430, 2093, 570, 2121),
            RecognizedLine("레더 카 코트, 블랙", 431, 2150, 679, 2185),
            RecognizedLine("63", 431, 2282, 506, 2309),
            RecognizedLine("브라운야드", 823, 2093, 958, 2121),
            RecognizedLine("레더 U팁 더비 슈즈, 블", 824, 2150, 1134, 2185),
            RecognizedLine("458,000원", 823, 2263, 1010, 2302)
        ),
        imageWidth = 1179
    )

    /** 위쪽 상품이 카테고리 줄 밑으로 잘렸고, 마지막 상품의 "루" 줄은 OCR이 놓쳤다. */
    val topCutWithCategories = RecognizedText(
        lines = listOf(
            RecognizedLine("좋아요 | 최근 본", 49, 225, 343, 278),
            RecognizedLine("상품 19", 49, 377, 162, 414),
            RecognizedLine("브랜드 12", 217, 379, 364, 414),
            RecognizedLine("스냅 이", 416, 379, 512, 412),
            RecognizedLine("전체", 43, 508, 105, 542),
            RecognizedLine("이비", 38, 591, 93, 623),
            RecognizedLine("30% 243,600원", 38, 654, 314, 692),
            RecognizedLine("1 127", 39, 723, 124, 749),
            RecognizedLine("신발", 148, 508, 211, 541),
            RecognizedLine("상의", 251, 508, 311, 541),
            RecognizedLine("아우터", 356, 508, 449, 541),
            RecognizedLine("블랙", 429, 592, 487, 623),
            RecognizedLine("398,000원", 431, 654, 616, 692),
            RecognizedLine("바지", 495, 508, 553, 541),
            RecognizedLine("내폴더 1", 567, 379, 685, 412),
            RecognizedLine("가방", 598, 508, 659, 541),
            RecognizedLine("콜", 822, 591, 852, 622),
            RecognizedLine("398,000원", 824, 653, 1009, 693),
            RecognizedLine("17", 825, 724, 891, 749),
            RecognizedLine("브라운야드", 37, 1346, 173, 1374),
            RecognizedLine("C-2 스웨터, 블랙", 38, 1403, 275, 1438),
            RecognizedLine("30% 138,600원", 38, 1466, 308, 1504),
            RecognizedLine("39", 77, 1536, 113, 1561),
            RecognizedLine("브라운야드", 430, 1346, 570, 1374),
            RecognizedLine("레더 카 코트, 블랙", 431, 1403, 677, 1438),
            RecognizedLine("980,000원", 431, 1466, 616, 1504),
            RecognizedLine("63", 457, 1535, 506, 1562),
            RecognizedLine("브라운야드", 823, 1346, 960, 1374),
            RecognizedLine("레더 U팁더비 슈즈, 블", 824, 1399, 1141, 1439),
            RecognizedLine("랙", 824, 1453, 850, 1485),
            RecognizedLine("458,000원", 824, 1517, 1009, 1555),
            RecognizedLine("브라운야드", 37, 2209, 175, 2237),
            RecognizedLine("5P 스트레이트 데님, 블", 38, 2263, 360, 2301),
            RecognizedLine("218,000원", 38, 2380, 215, 2418)
        ),
        imageWidth = 1179
    )
}
