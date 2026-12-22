#!/usr/bin/env bash
# check-notes.sh — 저장소에 적힌 SAP Note 번호가 data/sap-notes.yaml에 출처와 함께 등록됐는지 검증
#
# 동작:
#   1. data/sap-notes.yaml의 모든 항목에 source(번호와 제목을 확인한 공개 페이지)가 있는지 확인
#   2. 문서·데이터·스키마에서 "Note"/"KBA"/"노트"가 있는 줄, 머리글에 Note가 있는 표,
#      굵게 쓴 7자리 번호에서 6~7자리 숫자를 추출
#   3. 등록되지 않은 번호를 파일:줄로 출력
#
# 예시용 번호는 123456만 허용한다. 숫자가 Note 번호가 아니면 문장을 고쳐 구분한다.
#
# 한계: 번호가 등록돼 있는지만 본다. 문장이 Note 내용과 맞는지는 사람이 확인한다.
#
# 사용법:
#   ./scripts/check-notes.sh            # 경고만
#   ./scripts/check-notes.sh --strict   # 발견 시 실패 (CI)

set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$REPO_ROOT"

STRICT=0
if [[ "${1:-}" == "--strict" ]]; then
  STRICT=1
fi

DATA="data/sap-notes.yaml"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

grep -E '^[[:space:]]*- id:' "$DATA" | grep -oE '[0-9]{6,7}' | sort > "$TMP/ids"
echo "123456" | sort - "$TMP/ids" | uniq > "$TMP/allowed"

FAIL=0

DUP=$(uniq -d "$TMP/ids")
if [[ -n "$DUP" ]]; then
  echo "❌ 중복 등록된 Note: $(echo "$DUP" | tr '\n' ' ')"
  FAIL=1
fi

# source가 없는 항목
awk '
  /^[[:space:]]*- id:/ { if (id != "" && !src) print id; id = $3; gsub(/"/, "", id); src = 0 }
  /^[[:space:]]*source:[[:space:]]*https?:/ { src = 1 }
  END { if (id != "" && !src) print id }
' "$DATA" > "$TMP/nosource"
if [[ -s "$TMP/nosource" ]]; then
  echo "❌ source(공개 출처)가 없는 Note: $(tr '\n' ' ' < "$TMP/nosource")"
  FAIL=1
fi

# 저장소 전체 (빌드 산출물·변경 이력·스크립트 제외)
git ls-files -z -- '*.md' '*.mdc' '*.yaml' '*.yml' '*.json' '*.ts' '*.js' '*.html' '*.tmpl' '.windsurfrules' '.clinerules' \
  | tr '\0' '\n' \
  | grep -vE '(^|/)(CHANGELOG\.md|package-lock\.json|node_modules/|dist/)|^scripts/|^data/sap-notes\.yaml$' > "$TMP/files"

while IFS= read -r f; do
  [[ -f "$f" ]] || continue
  # Note를 언급한 줄, 머리글에 Note가 있는 표의 모든 행, 굵게 쓴 7자리 번호
  LC_ALL=C awk -v f="$f" '
    { low = tolower($0); hit = (low ~ /notes?([^a-z]|$)|sap_notes|kba|hinweis/ || $0 ~ /노트|ノート/) }
    /^[[:space:]]*\|/ { if (!intable) { intable = 1; notetable = hit } if (notetable) hit = 1 }
    !/^[[:space:]]*\|/ { intable = 0 }
    /\*\*[1-3][0-9][0-9][0-9][0-9][0-9][0-9]\*\*/ { hit = 1 }
    hit { print f ":" FNR ":" $0 }
  ' "$f"
done < "$TMP/files" > "$TMP/lines"

awk -v allowed="$TMP/allowed" '
  BEGIN { while ((getline x < allowed) > 0) ok[x] = 1 }
  {
    split($0, p, ":"); loc = p[1] ":" p[2]
    s = substr($0, length(loc) + 2)
    while (match(s, /[0-9]+/)) {
      n = substr(s, RSTART, RLENGTH)
      before = RSTART > 1 ? substr(s, RSTART - 1, 1) : ""
      after = substr(s, RSTART + RLENGTH, 1)
      s = substr(s, RSTART + RLENGTH)
      sub(/^000/, "", n)
      if (length(n) < 6 || length(n) > 7) continue
      if (before ~ /[A-Za-z_.,-]/ || after ~ /[A-Za-z_-]/) continue
      if (!(n in ok)) print loc ": " n
    }
  }
' "$TMP/lines" | sort -u > "$TMP/unknown"

COUNT=$(wc -l < "$TMP/unknown" | tr -d ' ')
if [[ "$COUNT" -gt 0 ]]; then
  echo "❌ 등록되지 않은 SAP Note 번호 ${COUNT}건:"
  sed 's/^/   /' "$TMP/unknown"
  FAIL=1
fi

echo "등록된 Note: $(wc -l < "$TMP/ids" | tr -d ' ')건"
if [[ "$FAIL" -eq 0 ]]; then
  echo "✅ 모든 SAP Note 번호가 출처와 함께 등록돼 있습니다"
elif [[ "$STRICT" -eq 1 ]]; then
  echo "번호를 공개 페이지에서 확인해 ${DATA}에 source와 함께 등록하거나, 확인되지 않으면 문서에서 지우세요"
  exit 1
fi
