package com.salect.salect.domain.ocr

/** 글자를 읽으려고 앱이 만든 캡처 복사본을 관리한다. 사용자 사진첩의 원본은 건드리지 않는다 (7-1장). */
interface CaptureFileStore {
    fun remove(imagePath: String)
}
