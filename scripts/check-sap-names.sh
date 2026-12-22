#!/usr/bin/env bash
# check-sap-names.sh — 존재하지 않는 SAP 객체 이름이 문서에 다시 들어오는 것을 막는다
#
# 로직:
#   저장소의 문서, 데이터, 코드에서 data/sap-names-invalid.yaml에 있는 이름을 찾는다.
#   이름 전체가 같을 때만 잡는다. CHANGELOG.md, scripts/, 목록 파일 자신은 보지 않는다.
#
# 사용법:
#   ./scripts/check-sap-names.sh
#   ./scripts/check-sap-names.sh --strict   # 발견 시 exit 1

set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$REPO_ROOT"

STRICT=0
if [[ "${1:-}" == "--strict" ]]; then
  STRICT=1
fi

LIST="data/sap-names-invalid.yaml"
TOTAL=$(grep -c '^"' "$LIST" || true)
if [[ "$TOTAL" -eq 0 ]]; then
  echo "❌ ${LIST}에서 이름을 읽지 못했습니다"
  exit 1
fi

# LC_ALL=C: macOS awk는 UTF-8 로캘에서 한글을 바이트 단위로 자르면 멈춘다
FOUND=$(git ls-files -- '*.md' '*.mdc' '*.yaml' '*.yml' '*.json' '*.ts' '*.js' '*.html' '*.tmpl' '.windsurfrules' \
  | grep -vE '(^|/)(CHANGELOG\.md|package-lock\.json)$|^scripts/|^data/sap-names-invalid\.yaml$' \
  | while IFS= read -r f; do if [[ -f "$f" ]]; then printf '%s\0' "$f"; fi; done \
  | LC_ALL=C xargs -0 awk -v list="$LIST" '
      BEGIN {
        while ((getline x < list) > 0)
          if (x ~ /^"/) { split(x, p, "\""); bad[p[2]] = (p[4] != "" ? " → " p[4] : "") }
      }
      {
        s = $0
        while (match(s, /[A-Za-z0-9_][A-Za-z0-9_-]*/)) {
          w = substr(s, RSTART, RLENGTH)
          s = substr(s, RSTART + RLENGTH)
          sub(/-+$/, "", w)
          if (w in bad) print FILENAME ":" FNR ": " w bad[w]
        }
      }')

if [[ -n "$FOUND" ]]; then
  echo "❌ 존재하지 않는 SAP 객체 이름 (${LIST}):"
  sed 's/^/   /' <<< "$FOUND"
  if [[ "$STRICT" -eq 1 ]]; then
    exit 1
  fi
  exit 0
fi

echo "✅ 잘못된 SAP 객체 이름 없음 (목록 ${TOTAL}개)"
