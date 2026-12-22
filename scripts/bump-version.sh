#!/usr/bin/env bash
# bump-version.sh — sapstack 버전 일괄 업데이트 및 sync 검증
#
# 사용법:
#   ./scripts/bump-version.sh 2.2.0       # 모든 version field 업데이트
#   ./scripts/bump-version.sh --check     # version 일치 검증 (CI용, 변경 없음)
#
# 업데이트 대상 (single source of truth):
#   - package.json (root)
#   - .claude-plugin/marketplace.json (최상위 + 모든 플러그인 엔트리)
#   - .claude-plugin/plugin.json, plugins/*/.claude-plugin/plugin.json
#   - mcp/package.json
#   - mcp/sapstack-server.json
#   - extension/package.json
#
# Phase 0 (v2.2.0) 확장: root package.json + sapstack-server.json 추가,
# --check 모드 도입으로 CI에서 sync 위반 자동 감지.

set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$REPO_ROOT"

# 대상 파일 목록 (의미적 그룹화)
TARGETS=(
  "package.json"
  ".claude-plugin/marketplace.json"
  ".claude-plugin/plugin.json"
  "mcp/package.json"
  "mcp/sapstack-server.json"
  "extension/package.json"
)
for manifest in plugins/*/.claude-plugin/plugin.json; do
  [[ -f "$manifest" ]] && TARGETS+=("$manifest")
done

# 설치 버전은 저장소 버전과 같다. version이 그대로면 사용자는 업데이트를 받지 못하므로
# marketplace.json은 엔트리의 version까지 모두 함께 올린다.
is_all_versions_file() {
  [[ "$1" == ".claude-plugin/marketplace.json" ]]
}

# version 값을 추출. marketplace.json은 서로 다른 값을 모두, 나머지는 첫 매치만.
extract_version() {
  local file="$1" all
  all=$(sed -nE 's/^[[:space:]]*"version"[[:space:]]*:[[:space:]]*"([^"]+)".*/\1/p' "$file")
  if is_all_versions_file "$file"; then
    sort -u <<< "$all" | paste -sd ' ' -
  else
    sed -n 1p <<< "$all"
  fi
}

# --check 모드: 모든 파일의 version이 동일한지 검증
if [[ "${1:-}" == "--check" ]]; then
  echo "🔍 sapstack 버전 sync 검증"
  echo ""

  # 기준 버전 = root package.json
  ref_version=$(extract_version package.json)
  if [[ -z "$ref_version" ]]; then
    echo "❌ 기준 파일(package.json)에서 version을 찾을 수 없음"
    exit 1
  fi

  mismatches=""
  for f in "${TARGETS[@]}"; do
    if [[ ! -f "$f" ]]; then
      echo "  ⚠️  $f — 파일 없음 (skip)"
      continue
    fi
    v=$(extract_version "$f")
    echo "  📄 $f → $v"
    if [[ "$v" != "$ref_version" ]]; then
      mismatches="${mismatches}❌ Mismatch: $f = $v (기준: $ref_version)"$'\n'
    fi
  done
  echo ""

  if [[ -n "$mismatches" ]]; then
    printf '%s' "$mismatches"
    echo ""
    echo "❌ 버전 sync 실패. ./scripts/bump-version.sh <version> 으로 일괄 갱신 필요."
    exit 1
  fi

  # 최신 git tag와 비교 (있는 경우 정보 제공)
  if git rev-parse --git-dir >/dev/null 2>&1; then
    latest_tag=$(git tag --sort=-version:refname 2>/dev/null | head -1 | sed 's/^v//')
    if [[ -n "$latest_tag" && "$latest_tag" != "$ref_version" ]]; then
      echo ""
      echo "ℹ️  참고: 최신 git tag = v$latest_tag, package.json = $ref_version"
      echo "    릴리스 직전이면 ./scripts/bump-version.sh $latest_tag 또는 새 버전 부여"
    fi
  fi

  echo ""
  echo "✅ 모든 파일의 version 일치: $ref_version"
  exit 0
fi

# 인자 검증
if [[ $# -ne 1 ]]; then
  echo "사용법: $0 <new-version> | --check"
  echo "예시:  $0 2.2.0"
  echo "       $0 --check"
  exit 1
fi

NEW_VERSION="$1"

# semver 검증
if ! [[ "$NEW_VERSION" =~ ^[0-9]+\.[0-9]+\.[0-9]+(-[a-z0-9.]+)?$ ]]; then
  echo "❌ 잘못된 버전 형식: $NEW_VERSION"
  echo "   올바른 예: 2.2.0, 2.2.0-rc.1, 3.0.0"
  exit 1
fi

echo "📦 sapstack 버전 업데이트: $NEW_VERSION"
echo ""

# version 치환: 첫 매치만, marketplace.json은 전부. awk라서 BSD/GNU 동작이 같다.
update_version() {
  local file="$1" all=0 tmp
  if [[ ! -f "$file" ]]; then
    echo "  ⚠️  $file — 파일 없음 (skip)"
    return
  fi
  if is_all_versions_file "$file"; then all=1; fi
  tmp=$(mktemp)
  awk -v v="$NEW_VERSION" -v all="$all" '
    (all || !done) && /^[[:space:]]*"version"[[:space:]]*:[[:space:]]*"[^"]*"/ {
      sub(/"version"[[:space:]]*:[[:space:]]*"[^"]*"/, "\"version\": \"" v "\"")
      done = 1
    }
    { print }
  ' "$file" > "$tmp"
  cat "$tmp" > "$file"   # 파일 권한 유지
  rm -f "$tmp"
  echo "  ✅ $file"
}

for f in "${TARGETS[@]}"; do
  update_version "$f"
done

echo ""
echo "✅ 버전 업데이트 완료: $NEW_VERSION"
echo ""
echo "검증:"
echo "  ./scripts/bump-version.sh --check"
echo ""
echo "다음 단계:"
echo "  1. CHANGELOG.md 업데이트 (## [$NEW_VERSION] - $(date +%Y-%m-%d))"
echo "  2. git diff 확인"
echo "  3. git commit -am \"chore: bump version to $NEW_VERSION\""
echo "  4. git tag v$NEW_VERSION"
echo "  5. git push origin main --tags"
