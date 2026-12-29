package com.salect.salect.presentation.capture

import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.WindowInsets
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.safeDrawing
import androidx.compose.foundation.layout.windowInsetsPadding
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.text.selection.SelectionContainer
import androidx.compose.material3.AlertDialog
import androidx.compose.material3.Button
import androidx.compose.material3.ButtonDefaults
import androidx.compose.material3.CircularProgressIndicator
import androidx.compose.material3.HorizontalDivider
import androidx.compose.material3.Icon
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.collectAsState
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.draw.rotate
import androidx.compose.ui.semantics.Role
import androidx.compose.ui.semantics.heading
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.semantics.stateDescription
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.tooling.preview.Preview
import com.salect.salect.domain.model.CapturedProduct
import com.salect.salect.domain.model.RecognizedText
import com.salect.salect.presentation.component.SalectDateTimeFormatter
import com.salect.salect.presentation.component.SalectPhotoPicker
import com.salect.salect.presentation.component.SalectPriceFormatter
import com.salect.salect.presentation.theme.SalectColors
import com.salect.salect.presentation.theme.SalectSpacing
import com.salect.salect.presentation.theme.SalectTheme
import org.jetbrains.compose.resources.painterResource
import salect.composeapp.generated.resources.Res
import salect.composeapp.generated.resources.ic_chevron_down

/** 캡처 인식률을 눈으로 확인하는 프로토타입 화면. 담기와 저장은 아직 하지 않는다. */
@Composable
fun CaptureScreen(viewModel: CaptureViewModel) {
    val uiState by viewModel.uiState.collectAsState()
    var failureMessage by rememberSaveable { mutableStateOf<String?>(null) }

    LaunchedEffect(viewModel) {
        viewModel.event.collect { event ->
            failureMessage = when (event) {
                is CaptureEvent.ShowReadFailure -> CaptureStrings.readFailure(event.count)
                is CaptureEvent.ShowTooManyImages -> CaptureStrings.tooManyImages(event.limit)
            }
        }
    }
    CaptureContentScreen(
        uiState = uiState,
        onAction = viewModel::onAction
    )
    if (uiState.isPickerPresented) {
        SalectPhotoPicker(
            selectionLimit = uiState.maxImageCount,
            onPick = { viewModel.onAction(CaptureAction.PickImages(it)) },
            onDismiss = { viewModel.onAction(CaptureAction.DismissPicker) }
        )
    }
    failureMessage?.let { message ->
        AlertDialog(
            onDismissRequest = { failureMessage = null },
            confirmButton = {
                TextButton(onClick = { failureMessage = null }) {
                    Text(CaptureStrings.CONFIRM)
                }
            },
            text = { Text(message) }
        )
    }
}

@Composable
private fun CaptureContentScreen(
    uiState: CaptureUiState,
    onAction: (CaptureAction) -> Unit
) {
    Column(
        modifier = Modifier
            .fillMaxSize()
            .background(SalectColors.bgDefault)
            .windowInsetsPadding(WindowInsets.safeDrawing)
    ) {
        LazyColumn(
            modifier = Modifier
                .weight(1f)
                .fillMaxWidth()
                .background(SalectColors.bgSubtle),
            contentPadding = PaddingValues(SalectSpacing.space16),
            verticalArrangement = Arrangement.spacedBy(SalectSpacing.space24)
        ) {
            if (uiState.items.isEmpty() && !uiState.isReading) {
                item(key = "empty") {
                    CaptureCard {
                        CaptureText(CaptureStrings.EMPTY, isSecondary = true)
                    }
                }
            }
            items(uiState.items, key = { it.id }) { item ->
                CaptureItemSection(item)
            }
            if (uiState.isReading) {
                item(key = "reading") {
                    CaptureReadingRow()
                }
            }
        }
        Button(
            onClick = { onAction(CaptureAction.ClickPick) },
            modifier = Modifier
                .fillMaxWidth()
                .padding(SalectSpacing.space16)
                .heightIn(min = SalectSpacing.sizeTouchTarget),
            enabled = !uiState.isReading,
            shape = RoundedCornerShape(SalectSpacing.radiusButton),
            colors = ButtonDefaults.buttonColors(
                containerColor = SalectColors.bgInverse,
                contentColor = SalectColors.textInverse,
                disabledContainerColor = SalectColors.bgActionDisabled,
                disabledContentColor = SalectColors.textDisabled
            )
        ) {
            Text(CaptureStrings.PICK, style = MaterialTheme.typography.bodyLarge)
        }
    }
}

@Composable
private fun CaptureReadingRow() {
    Column(
        modifier = Modifier.fillMaxWidth(),
        horizontalAlignment = Alignment.CenterHorizontally,
        verticalArrangement = Arrangement.spacedBy(SalectSpacing.space8)
    ) {
        CircularProgressIndicator(color = SalectColors.iconSecondary)
        Text(CaptureStrings.READING, color = SalectColors.textSecondary)
    }
}

/** iOS `List`의 섹션처럼 행을 흰 카드로 묶는다. */
@Composable
private fun CaptureCard(content: @Composable () -> Unit) {
    Column(
        modifier = Modifier
            .fillMaxWidth()
            .clip(RoundedCornerShape(SalectSpacing.radiusDialog))
            .background(SalectColors.bgDefault)
    ) {
        content()
    }
}

@Composable
private fun CaptureText(text: String, isSecondary: Boolean = false) {
    Text(
        text = text,
        modifier = Modifier.fillMaxWidth().padding(SalectSpacing.layoutCardPadding),
        color = if (isSecondary) SalectColors.textSecondary else SalectColors.textPrimary
    )
}

@Composable
private fun CaptureItemSection(item: CaptureItem) {
    val productCount = (item.result as? CaptureItem.Result.Success)?.products?.size ?: 0

    Column(verticalArrangement = Arrangement.spacedBy(SalectSpacing.space8)) {
        Text(
            text = CaptureStrings.summary(count = productCount, seconds = item.elapsedSeconds),
            modifier = Modifier.padding(horizontal = SalectSpacing.layoutCardPadding).semantics { heading() },
            color = SalectColors.textSecondary,
            style = MaterialTheme.typography.bodySmall
        )
        CaptureCard {
            when (val result = item.result) {
                is CaptureItem.Result.Success -> CaptureSuccessRows(result)
                is CaptureItem.Result.Failure -> CaptureText(
                    if (result.error.isRetryable) CaptureStrings.FAILED_RETRYABLE else CaptureStrings.FAILED
                )
            }
        }
    }
}

@Composable
private fun CaptureSuccessRows(result: CaptureItem.Result.Success) {
    CaptureFieldRow(
        label = CaptureStrings.CAPTURED_AT,
        value = result.capturedAt?.let(SalectDateTimeFormatter::dateTime),
        modifier = Modifier.padding(SalectSpacing.layoutCardPadding),
        missing = CaptureStrings.NO_CAPTURED_AT
    )
    HorizontalDivider(color = SalectColors.borderDefault)
    if (result.products.isEmpty()) {
        CaptureText(CaptureStrings.NO_PRODUCT)
        HorizontalDivider(color = SalectColors.borderDefault)
    }
    result.products.forEach { product ->
        CaptureProductRow(product)
        HorizontalDivider(color = SalectColors.borderDefault)
    }
    CaptureRawText(result.text)
}

@Composable
private fun CaptureProductRow(product: CapturedProduct) {
    val name = product.name?.let { if (product.isNamePartial) "$it ${CaptureStrings.PARTIAL}" else it }

    Column(
        modifier = Modifier.padding(SalectSpacing.layoutCardPadding),
        verticalArrangement = Arrangement.spacedBy(SalectSpacing.space8)
    ) {
        if (product.isInputRequired) {
            Text(
                text = CaptureStrings.INPUT_REQUIRED,
                color = SalectColors.textPrimary,
                fontWeight = FontWeight.Bold,
                style = MaterialTheme.typography.bodySmall
            )
        }
        CaptureFieldRow(label = CaptureStrings.BRAND, value = product.brand)
        CaptureFieldRow(label = CaptureStrings.NAME, value = name)
        CaptureFieldRow(
            label = CaptureStrings.SALE_PRICE,
            value = product.salePrice?.let(SalectPriceFormatter::price)
        )
        CaptureFieldRow(
            label = CaptureStrings.DISPLAYED_DISCOUNT_RATE,
            value = product.displayedDiscountRate?.let(SalectPriceFormatter::discountRate),
            missing = CaptureStrings.NO_DISCOUNT
        )
    }
}

@Composable
private fun CaptureRawText(text: RecognizedText) {
    var isExpanded by rememberSaveable { mutableStateOf(false) }

    Row(
        modifier = Modifier
            .fillMaxWidth()
            .heightIn(min = SalectSpacing.sizeTouchTarget)
            .clickable(role = Role.Button) { isExpanded = !isExpanded }
            .semantics {
                stateDescription = if (isExpanded) CaptureStrings.EXPANDED else CaptureStrings.COLLAPSED
            }
            .padding(horizontal = SalectSpacing.layoutCardPadding),
        horizontalArrangement = Arrangement.SpaceBetween,
        verticalAlignment = Alignment.CenterVertically
    ) {
        Text(CaptureStrings.RAW_TEXT, color = SalectColors.textPrimary)
        Icon(
            painter = painterResource(Res.drawable.ic_chevron_down),
            contentDescription = null,
            modifier = Modifier.rotate(if (isExpanded) 180f else 0f),
            tint = SalectColors.iconSecondary
        )
    }
    if (isExpanded) {
        SelectionContainer {
            Text(
                text = text.lines.joinToString("\n") { it.text },
                modifier = Modifier
                    .fillMaxWidth()
                    .padding(horizontal = SalectSpacing.layoutCardPadding)
                    .padding(bottom = SalectSpacing.layoutCardPadding),
                color = SalectColors.textPrimary,
                style = MaterialTheme.typography.bodySmall
            )
        }
    }
}

/** [missing]이 없으면 [value]가 꼭 있어야 하는 항목으로 보고, 못 읽었을 때 강조한다. */
@Composable
private fun CaptureFieldRow(
    label: String,
    value: String?,
    modifier: Modifier = Modifier,
    missing: String? = null
) {
    Row(
        modifier = modifier.fillMaxWidth(),
        horizontalArrangement = Arrangement.spacedBy(SalectSpacing.space16)
    ) {
        Text(label, color = SalectColors.textSecondary)
        Text(
            text = value ?: missing ?: CaptureStrings.MISSING,
            modifier = Modifier.weight(1f),
            color = if (value == null && missing == null) SalectColors.statusDangerText else SalectColors.textPrimary,
            textAlign = TextAlign.End
        )
    }
}

@Preview
@Composable
private fun CaptureContentScreenPreview() {
    SalectTheme {
        CaptureContentScreen(uiState = CaptureUiState(maxImageCount = 10), onAction = {})
    }
}
