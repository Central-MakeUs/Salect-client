import Shared

struct TermsUiState {
    var loadState = TermsLoadState.loading

    /// 동의한 약관의 종류
    var agreedTypes: Set<String> = []

    var isContinueEnabled = false

    var isSigningUp = false

    var terms: [Terms] {
        if case .loaded(let terms) = loadState {
            return terms
        } else {
            return []
        }
    }

    /// 동의를 받는 약관. 가입할 때는 이 중에서 동의한 것만 보낸다.
    var agreementTerms: [Terms] { terms.filter(\.isAgreementNeeded) }

    /// 동의 없이 문서만 보여 주는 약관
    var linkTerms: [Terms] { terms.filter { !$0.isAgreementNeeded && $0.url != nil } }

    var agreedTerms: [Terms] { agreementTerms.filter(isAgreed) }

    var isAllAgreed: Bool { !agreementTerms.isEmpty && agreementTerms.allSatisfy(isAgreed) }

    func isAgreed(_ terms: Terms) -> Bool { agreedTypes.contains(terms.type) }
}
