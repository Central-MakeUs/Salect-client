package com.salect.salect.logging

/** 플랫폼 로그에 오류를 남긴다. 캡처에서 읽은 글자나 개인정보는 [message]에 넣지 않는다(11, 15장). */
internal expect fun logError(tag: String, message: String)
