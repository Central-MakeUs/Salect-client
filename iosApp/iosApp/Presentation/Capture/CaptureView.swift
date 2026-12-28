import Shared
import SwiftUI

/// 캡처 인식률을 눈으로 확인하는 프로토타입 화면. 담기와 저장은 아직 하지 않는다.
struct CaptureView: View {
    @StateObject private var viewModel: CaptureViewModel

    @State private var failureMessage: String?

    private var isFailurePresented: Binding<Bool> {
        Binding(get: { failureMessage != nil }, set: { if !$0 { failureMessage = nil } })
    }

    private var isPickerPresented: Binding<Bool> {
        Binding(
            get: { viewModel.uiState.isPickerPresented },
            set: { if !$0 { viewModel.onAction(.dismissPicker) } }
        )
    }

    var body: some View {
        CaptureContentView(uiState: viewModel.uiState, onAction: viewModel.onAction)
            .sheet(isPresented: isPickerPresented) {
                SalectPhotoPicker(selectionLimit: viewModel.uiState.maxImageCount) { captures in
                    viewModel.onAction(.pickImages(captures))
                }
                .ignoresSafeArea()
            }
            .alert(failureMessage ?? "", isPresented: isFailurePresented) {
                Button(CaptureStrings.confirm, role: .cancel) {}
            }
            .onReceive(viewModel.event) { event in
                switch event {
                case .showReadFailure(let count):
                    failureMessage = CaptureStrings.readFailure(count: count)
                case .showTooManyImages(let limit):
                    failureMessage = CaptureStrings.tooManyImages(limit: limit)
                }
            }
    }

    init(viewModel: @autoclosure @escaping () -> CaptureViewModel) {
        _viewModel = StateObject(wrappedValue: viewModel())
    }
}

private struct CaptureContentView: View {
    let uiState: CaptureUiState

    let onAction: (CaptureAction) -> Void

    var body: some View {
        VStack(spacing: 0) {
            List {
                if uiState.items.isEmpty && !uiState.isReading {
                    Text(CaptureStrings.empty)
                        .foregroundColor(SalectColors.textSecondary)
                }
                ForEach(uiState.items) { item in
                    CaptureItemSection(item: item)
                }
                if uiState.isReading {
                    ProgressView(CaptureStrings.reading)
                }
            }
            Button {
                onAction(.clickPick)
            } label: {
                Text(CaptureStrings.pick)
                    .foregroundColor(uiState.isReading ? SalectColors.textDisabled : SalectColors.textInverse)
                    .frame(maxWidth: .infinity, minHeight: 44)
            }
            .buttonStyle(.borderedProminent)
            .tint(SalectColors.bgInverse)
            .disabled(uiState.isReading)
            .padding()
        }
    }
}

private struct CaptureItemSection: View {
    let item: CaptureItem

    private var productCount: Int {
        if case .success(let products, _, _) = item.result { return products.count } else { return 0 }
    }

    var body: some View {
        Section {
            switch item.result {
            case .success(let products, let text, let capturedAt):
                CaptureFieldRow(
                    label: CaptureStrings.capturedAt,
                    value: capturedAt.map(SalectDateTimeFormatter.dateTime),
                    missing: CaptureStrings.noCapturedAt
                )
                if products.isEmpty {
                    Text(CaptureStrings.noProduct)
                }
                ForEach(products) { product in
                    CaptureProductRow(product: product.value)
                }
                DisclosureGroup(CaptureStrings.rawText) {
                    Text(text.lines.map(\.text).joined(separator: "\n"))
                        .font(.footnote)
                        .textSelection(.enabled)
                }
            case .failure(let error):
                Text(error.isRetryable ? CaptureStrings.failedRetryable : CaptureStrings.failed)
            }
        } header: {
            Text(CaptureStrings.summary(count: productCount, seconds: item.elapsedSeconds))
        }
    }
}

private struct CaptureProductRow: View {
    let product: CapturedProduct

    private var name: String? {
        product.name.map { product.isNamePartial ? "\($0) \(CaptureStrings.partial)" : $0 }
    }

    var body: some View {
        VStack(spacing: 8) {
            if product.isInputRequired {
                Text(CaptureStrings.inputRequired)
                    .font(.footnote.bold())
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            CaptureFieldRow(label: CaptureStrings.brand, value: product.brand)
            CaptureFieldRow(label: CaptureStrings.name, value: name)
            CaptureFieldRow(
                label: CaptureStrings.salePrice,
                value: product.salePrice.map { SalectPriceFormatter.price($0.int64Value) }
            )
            CaptureFieldRow(
                label: CaptureStrings.displayedDiscountRate,
                value: product.displayedDiscountRate.map { SalectPriceFormatter.discountRate($0.int32Value) },
                missing: CaptureStrings.noDiscount
            )
        }
        .padding(.vertical, 4)
    }
}

private struct CaptureFieldRow: View {
    let label: String

    let value: String?

    var missing: String?

    var body: some View {
        HStack(alignment: .top) {
            Text(label)
                .foregroundColor(SalectColors.textSecondary)
            Spacer()
            Text(value ?? missing ?? CaptureStrings.missing)
                .foregroundColor(value == nil && missing == nil ? SalectColors.statusDangerText : SalectColors.textPrimary)
                .multilineTextAlignment(.trailing)
        }
    }
}

struct CaptureView_Previews: PreviewProvider {
    static var previews: some View {
        CaptureContentView(uiState: CaptureUiState(maxImageCount: 10), onAction: { _ in })
    }
}
