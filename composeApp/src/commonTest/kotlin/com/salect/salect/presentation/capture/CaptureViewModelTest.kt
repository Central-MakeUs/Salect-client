package com.salect.salect.presentation.capture

import androidx.lifecycle.viewModelScope
import com.salect.salect.domain.common.AppError
import com.salect.salect.domain.common.AppResult
import com.salect.salect.domain.model.RecognizedLine
import com.salect.salect.domain.model.RecognizedText
import com.salect.salect.domain.ocr.CaptureFileStore
import com.salect.salect.domain.policy.CaptureCountPolicy
import com.salect.salect.domain.policy.CaptureTextPolicy
import com.salect.salect.domain.policy.RereadLinePolicy
import com.salect.salect.domain.usecase.ReadCaptureUseCase
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.ExperimentalCoroutinesApi
import kotlinx.coroutines.cancel
import kotlinx.coroutines.launch
import kotlinx.coroutines.test.TestScope
import kotlinx.coroutines.test.UnconfinedTestDispatcher
import kotlinx.coroutines.test.advanceUntilIdle
import kotlinx.coroutines.test.resetMain
import kotlinx.coroutines.test.runTest
import kotlinx.coroutines.test.setMain
import kotlin.test.AfterTest
import kotlin.test.BeforeTest
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertFalse
import kotlin.test.assertIs
import kotlin.test.assertTrue

@OptIn(ExperimentalCoroutinesApi::class)
class CaptureViewModelTest {
    private val dispatcher = UnconfinedTestDispatcher()

    private val events = mutableListOf<CaptureEvent>()

    private val removedPaths = mutableSetOf<String>()

    private fun TestScope.makeViewModel(vararg results: AppResult<RecognizedText>): CaptureViewModel {
        val viewModel = CaptureViewModel(
            readCaptureUseCase = ReadCaptureUseCase(
                recognizer = FakeCaptureTextRecognizer(results.toList()),
                timeReader = { null },
                captureTextPolicy = CaptureTextPolicy(),
                rereadLinePolicy = RereadLinePolicy()
            ),
            captureCountPolicy = CaptureCountPolicy(),
            captureFileStore = object : CaptureFileStore {
                override fun remove(imagePath: String) {
                    removedPaths += imagePath
                }
            }
        )

        backgroundScope.launch(dispatcher) { viewModel.event.collect { events += it } }
        return viewModel
    }

    private fun picked(vararg paths: String): List<AppResult<String>> = paths.map { AppResult.Success(it) }

    private fun success(text: String): AppResult<RecognizedText> =
        AppResult.Success(RecognizedText(listOf(RecognizedLine(text, 40, 1500, 400, 1540)), imageWidth = 1179))

    @BeforeTest
    fun setUp() = Dispatchers.setMain(dispatcher)

    @AfterTest
    fun tearDown() = Dispatchers.resetMain()

    @Test
    fun `캡처를 읽으면 로딩을 거쳐 상품을 보여 준다`() = runTest(dispatcher) {
        val viewModel = makeViewModel(success("30% 41,930원"))

        assertFalse(viewModel.uiState.value.isReading)
        viewModel.onAction(CaptureAction.PickImages(picked("a")))
        assertTrue(viewModel.uiState.value.isReading)
        advanceUntilIdle()

        val result = assertIs<CaptureItem.Result.Success>(viewModel.uiState.value.items.single().result)

        assertEquals(listOf<Long?>(41_930), result.products.map { it.salePrice })
        assertFalse(viewModel.uiState.value.isReading)
        assertTrue(events.isEmpty())
        assertEquals(setOf("a"), removedPaths)
    }

    @Test
    fun `일부가 실패해도 나머지를 읽고 실패한 수를 알린다`() = runTest(dispatcher) {
        val failure = AppResult.Failure(AppError.NotFound())
        val viewModel = makeViewModel(failure, success("59,900원"))

        viewModel.onAction(CaptureAction.PickImages(picked("a", "b") + failure))
        advanceUntilIdle()

        val items = viewModel.uiState.value.items
        val error = assertIs<CaptureItem.Result.Failure>(items.first().result).error

        assertEquals(3, items.size)
        assertEquals(3, items.map { it.id }.toSet().size)
        assertEquals("NOT_FOUND", error.code)
        assertFalse(error.isRetryable)
        assertEquals(listOf<CaptureEvent>(CaptureEvent.ShowReadFailure(2)), events)
        assertEquals(setOf("a", "b"), removedPaths)
    }

    @Test
    fun `모두 가져오지 못하면 빈 상태가 아니라 실패를 보여 준다`() = runTest(dispatcher) {
        val failure = AppResult.Failure(AppError.Unknown())
        val viewModel = makeViewModel()

        viewModel.onAction(CaptureAction.PickImages(listOf(failure, failure)))
        advanceUntilIdle()

        assertEquals(2, viewModel.uiState.value.items.size)
        assertEquals(listOf<CaptureEvent>(CaptureEvent.ShowReadFailure(2)), events)
    }

    @Test
    fun `열 장을 넘기면 읽지 않고 복사본을 지운다`() = runTest(dispatcher) {
        val failure = AppResult.Failure(AppError.Unknown())
        val viewModel = makeViewModel()

        viewModel.onAction(CaptureAction.PickImages(picked("a") + List(10) { failure }))
        advanceUntilIdle()

        assertFalse(viewModel.uiState.value.isReading)
        assertEquals(listOf<CaptureEvent>(CaptureEvent.ShowTooManyImages(10)), events)
        assertEquals(setOf("a"), removedPaths)
    }

    @Test
    fun `아무것도 고르지 않으면 그대로 둔다`() = runTest(dispatcher) {
        val viewModel = makeViewModel()

        viewModel.onAction(CaptureAction.ClickPick)
        assertTrue(viewModel.uiState.value.isPickerPresented)
        viewModel.onAction(CaptureAction.DismissPicker)
        assertFalse(viewModel.uiState.value.isPickerPresented)
        viewModel.onAction(CaptureAction.ClickPick)
        viewModel.onAction(CaptureAction.PickImages(emptyList()))
        advanceUntilIdle()

        assertEquals(CaptureUiState(maxImageCount = 10), viewModel.uiState.value)
        assertTrue(events.isEmpty())
    }

    @Test
    fun `읽는 도중 취소되면 읽지 않은 복사본까지 지운다`() = runTest(dispatcher) {
        val viewModel = makeViewModel(success("59,900원"), success("59,900원"))

        viewModel.onAction(CaptureAction.PickImages(picked("a", "b")))
        viewModel.viewModelScope.cancel()
        advanceUntilIdle()

        assertTrue(viewModel.uiState.value.items.isEmpty())
        assertEquals(setOf("a", "b"), removedPaths)
    }
}
