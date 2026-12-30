package com.salect.salect.data.local

import com.salect.salect.domain.common.AppResult

/** 플랫폼 보안 저장소(iOS는 키체인)에 토큰을 두는 저장소. 플랫폼에서 구현한다. 저장과 삭제의 성공 값은 쓰지 않는다. */
interface AuthTokenStore {
    fun save(tokens: AuthTokens): AppResult<*>

    /** 저장된 토큰이 없으면 null을 담는다. */
    fun load(): AppResult<AuthTokens?>

    fun clear(): AppResult<*>
}
