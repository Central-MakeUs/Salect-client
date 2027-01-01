import Shared

enum TermsAction {
    case clickBack

    case clickRetry

    case clickAgreeAll

    case clickAgree(Terms)

    case clickDetail(Terms)

    case clickContinue
}
