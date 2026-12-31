import Shared

enum TermsLoadState {
    case loading

    case loaded([Terms])

    case failed(AppError)
}
