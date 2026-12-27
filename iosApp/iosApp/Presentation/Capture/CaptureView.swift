import Shared
import SwiftUI

/// 캡처 인식률을 눈으로 확인하는 프로토타입 화면. 담기와 저장은 아직 하지 않는다.
struct CaptureView: View {
    private static let maxImageCount = 10

    @StateObject private var viewModel: CaptureViewModel

    private var isPickerPresented: Binding<Bool> {
        Binding(
            get: { viewModel.uiState.isPickerPresented },
            set: { if !$0 { viewModel.onAction(.dismissPicker) } }
        )
    }

    var body: some View {
        CaptureContentView(uiState: viewModel.uiState, onAction: viewModel.onAction)
            .sheet(isPresented: isPickerPresented) {
                SalectPhotoPicker(selectionLimit: Self.maxImageCount) { urls in
                    viewModel.onAction(.pickImages(urls))
                }
                .ignoresSafeArea()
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
                        .foregroundColor(.secondary)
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
                    .frame(maxWidth: .infinity, minHeight: 44)
            }
            .buttonStyle(.borderedProminent)
            .disabled(uiState.isReading)
            .padding()
        }
    }
}

private struct CaptureItemSection: View {
    let item: CaptureItem

    var body: some View {
        Section {
            if let reading = item.reading {
                if item.products.isEmpty {
                    Text(CaptureStrings.noProduct)
                }
                ForEach(item.products) { product in
                    CaptureProductRow(product: product.value)
                }
                DisclosureGroup(CaptureStrings.rawText) {
                    Text(reading.text.lines.map(\.text).joined(separator: "\n"))
                        .font(.footnote)
                        .textSelection(.enabled)
                }
            } else {
                Text(CaptureStrings.failed)
            }
        } header: {
            Text(
                CaptureStrings.summary(count: item.products.count, seconds: item.elapsedSeconds)
            )
        }
    }
}

private struct CaptureProductRow: View {
    let product: CapturedProduct

    var body: some View {
        VStack(spacing: 8) {
            if product.isInputRequired {
                Text(CaptureStrings.inputRequired)
                    .font(.footnote.bold())
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            CaptureFieldRow(label: CaptureStrings.brand, value: product.brand)
            CaptureFieldRow(label: CaptureStrings.name, value: product.name)
            CaptureFieldRow(
                label: CaptureStrings.salePrice,
                value: product.salePrice.map { CaptureStrings.price($0.int64Value) }
            )
            CaptureFieldRow(
                label: CaptureStrings.discountRate,
                value: product.displayedDiscountRate.map { CaptureStrings.rate($0.int32Value) },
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
                .foregroundColor(.secondary)
            Spacer()
            Text(value ?? missing ?? CaptureStrings.missing)
                .foregroundColor(value == nil && missing == nil ? .red : .primary)
                .multilineTextAlignment(.trailing)
        }
    }
}

struct CaptureView_Previews: PreviewProvider {
    static var previews: some View {
        CaptureContentView(uiState: CaptureUiState(), onAction: { _ in })
    }
}
