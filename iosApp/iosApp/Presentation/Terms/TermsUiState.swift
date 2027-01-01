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

    var agreedTerms: [Terms] { terms.filter(isAgreed) }

    var isAllAgreed: Bool { !terms.isEmpty && terms.allSatisfy(isAgreed) }

    func isAgreed(_ terms: Terms) -> Bool { agreedTypes.contains(terms.type) }
}
