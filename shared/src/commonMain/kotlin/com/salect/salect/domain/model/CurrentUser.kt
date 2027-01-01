package com.salect.salect.domain.model

/** 이 기기를 쓰는 사람. 서버가 회원을 구분하는 값을 주지 않아 로그인 여부만 나눈다. */
enum class CurrentUser {
    GUEST,
    MEMBER
}
