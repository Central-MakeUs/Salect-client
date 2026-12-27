#!/bin/sh
# iosApp을 SwiftLint로 검사한다. 규칙: iosApp/.swiftlint.yml
set -eu

VERSION=0.65.1
cd "$(dirname "$0")/.."

if ! command -v swiftlint >/dev/null 2>&1; then
    echo "SwiftLint가 없습니다. brew install swiftlint 로 설치하세요." >&2
    exit 1
fi

if [ "$(swiftlint version)" != "$VERSION" ]; then
    echo "주의: CI는 SwiftLint ${VERSION}을 씁니다. (설치된 버전: $(swiftlint version))" >&2
fi

exec swiftlint lint --config iosApp/.swiftlint.yml iosApp
