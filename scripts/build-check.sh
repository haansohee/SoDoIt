#!/bin/bash
# SoDoIt 빌드 검증 — PostToolUse Hook · ios-release-checklist 스킬 · 수동 실행이 공통으로 호출한다.
# 사용: bash scripts/build-check.sh [추가 xcodebuild 인자...]
set -o pipefail

cd "$(dirname "$0")/.." || exit 1

PROJECT="SoDoIt.xcodeproj"
SCHEME="SoDoIt"
DEST="platform=iOS Simulator,name=iPhone 17 Pro"

OUTPUT=$(xcodebuild -project "$PROJECT" -scheme "$SCHEME" \
  -destination "$DEST" build "$@" 2>&1)
STATUS=$?

# 수백 줄짜리 원본 대신 에러·경고·결과만 남긴다 (컨텍스트 절약)
echo "$OUTPUT" | grep -E "error:|warning:" | sort -u
echo "$OUTPUT" | grep -E "^\*\* BUILD (SUCCEEDED|FAILED)" || {
  [ $STATUS -ne 0 ] && echo "** BUILD FAILED **"
}

exit $STATUS
