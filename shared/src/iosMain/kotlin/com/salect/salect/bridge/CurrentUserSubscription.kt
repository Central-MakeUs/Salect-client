package com.salect.salect.bridge

import com.salect.salect.domain.model.CurrentUser
import com.salect.salect.domain.usecase.ObserveCurrentUserUseCase
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.cancel
import kotlinx.coroutines.flow.launchIn
import kotlinx.coroutines.flow.onEach

/** Swift에서 현재 사용자를 구독한다. 지금 값부터 메인 스레드로 알리고, [cancel]을 부를 때까지 이어진다. */
class CurrentUserSubscription(
    observeCurrentUserUseCase: ObserveCurrentUserUseCase,
    onChange: (CurrentUser) -> Unit
) {
    private val scope = CoroutineScope(SupervisorJob() + Dispatchers.Main)

    fun cancel() {
        scope.cancel()
    }

    init {
        observeCurrentUserUseCase().onEach { onChange(it) }.launchIn(scope)
    }
}
