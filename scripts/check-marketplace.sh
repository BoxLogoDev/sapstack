#!/usr/bin/env bash
# check-marketplace.sh — Claude Code 플러그인 설치 구성 검사 (claude CLI 불필요, jq만 사용)
#
# 공식 스키마: https://code.claude.com/docs/en/plugins/marketplace-reference
#
#   1. marketplace.json: name, owner.name, plugins[] 필수 필드와 이름 규칙
#   2. 각 엔트리: source가 ./ 로 시작하고 실제 디렉토리이며 스킬이 있음
#   3. plugin.json: 엔트리와 이름·버전이 같음
#   4. plugins/ 아래 모든 디렉토리가 등록됨
#   5. 루트 플러그인(source "./")이 모든 스킬과 에이전트를 빠짐없이 싣고 있음
#   6. 루트 agents/, commands/ 문서가 설치 루트를 밝히고, 적힌 파일 경로가 실제로 있음
#
# 한계: 모듈 하나만 설치하면 그 모듈의 디렉토리만 복사됩니다. data/, docs/, agents/,
# commands/ 와 다른 모듈은 "sapstack" 플러그인을 설치해야 함께 옵니다.
#
# 사용법:
#   ./scripts/check-marketplace.sh
#   ./scripts/check-marketplace.sh <marketplace.json>   # 다른 파일을 같은 저장소 기준으로 검사

set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
MARKETPLACE=".claude-plugin/marketplace.json"
if [[ $# -gt 0 ]]; then
  MARKETPLACE="$(cd "$(dirname "$1")" && pwd)/$(basename "$1")"
fi
cd "$REPO_ROOT"

if ! command -v jq >/dev/null 2>&1; then
  echo "❌ jq가 설치되지 않음 — https://jqlang.org 참고"
  exit 1
fi
if [[ ! -f "$MARKETPLACE" ]]; then
  echo "❌ $MARKETPLACE 파일 없음"
  exit 1
fi
if ! jq -e 'type == "object"' "$MARKETPLACE" >/dev/null 2>&1; then
  echo "❌ JSON 파싱 실패: $MARKETPLACE"
  exit 1
fi

ERRORS=0
fail() {
  echo "❌ $*"
  ERRORS=$((ERRORS + 1))
}
# 여러 줄 출력을 줄마다 오류로 기록
fail_lines() {
  local line
  while IFS= read -r line; do
    [[ -z "$line" ]] || fail "$line"
  done <<< "$1"
}

# ── 1. 스키마 ─────────────────────────────────────────
SCHEMA_ERRORS=$(jq -r '
  def kebab: type == "string" and test("^[a-z0-9]+([.-][a-z0-9]+)*$");
  def person: type == "object" and (.name | type == "string" and length > 0);
  (if .name | kebab then empty else "name: kebab-case 문자열이어야 함 (현재: \(.name))" end),
  (if .owner | person then empty else "owner: { \"name\": ... } 객체 필요" end),
  (if (.plugins | type) == "array" and (.plugins | length) > 0 then empty else "plugins: 비어 있지 않은 배열 필요" end),
  (.plugins // [] | if type == "array" then to_entries[] else empty end
    | .key as $i | .value as $p
    | "plugins[\($i)]" as $at
    | if ($p | type) != "object" then "\($at): 객체가 아님" else
        (if $p.name | kebab then empty else "\($at).name: kebab-case여야 함 (현재: \($p.name)). 표시 이름은 displayName에" end),
        (if ($p.source | type) != "string" then "\($at).source: 문자열 필요 (\"./plugins/<이름>\" 또는 \"./\")"
         elif ($p.source | startswith("./") | not) then "\($at).source: ./ 로 시작해야 함 (현재: \($p.source))"
         elif ($p.source | split("/") | index("..")) != null then "\($at).source: .. 사용 불가"
         else empty end),
        (["id", "path"][] as $k | if $p | has($k) then "\($at).\($k): 공식 필드가 아님 (id→name, path→source)" else empty end),
        (if ($p.description | type) == "string" and ($p.description | length) > 0 and ($p.description | length) <= 1024 then empty
         else "\($at).description: 1~1024자 문자열 필요" end),
        (if ($p.version | type) == "string" then empty else "\($at).version: 문자열 필요" end),
        (if ($p | has("author") | not) or ($p.author | person) then empty else "\($at).author: { \"name\": ... } 객체 필요" end),
        (if ($p | has("keywords") | not) or ($p.keywords | type == "array" and all(.[]; type == "string")) then empty
         else "\($at).keywords: 문자열 배열 필요" end)
      end)
' "$MARKETPLACE")
fail_lines "$SCHEMA_ERRORS"

# 스키마가 깨졌으면 아래 검사는 의미가 없다
if [[ -n "$SCHEMA_ERRORS" ]]; then
  echo ""
  echo "오류: $ERRORS"
  exit 1
fi

DUPLICATES=$(jq -r '.plugins[].name' "$MARKETPLACE" | sort | uniq -d)
[[ -z "$DUPLICATES" ]] || fail "중복 plugin name: $DUPLICATES"

# ── 2~3. 엔트리별 파일 ────────────────────────────────
SOURCES=""
HAS_ROOT=0
PLUGIN_COUNT=0
while IFS=$'\t' read -r name source version; do
  PLUGIN_COUNT=$((PLUGIN_COUNT + 1))
  dir="${source#./}"
  dir="${dir%/}"
  if [[ -z "$dir" ]]; then
    HAS_ROOT=1
    dir="."
    [[ -f .claude-plugin/plugin.json ]] || fail "[$name] .claude-plugin/plugin.json 없음"
  else
    SOURCES="$SOURCES$dir"$'\n'
    if [[ ! -d "$dir" ]]; then
      fail "[$name] source 디렉토리 없음: $dir"
      continue
    fi
    skill_count=0
    for skill in "$dir"/skills/*/SKILL.md; do
      [[ ! -f "$skill" ]] || skill_count=$((skill_count + 1))
    done
    (( skill_count > 0 )) || fail "[$name] $dir/skills/<이름>/SKILL.md 없음"
  fi

  manifest="$dir/.claude-plugin/plugin.json"
  if [[ -f "$manifest" ]]; then
    if ! jq -e 'type == "object"' "$manifest" >/dev/null 2>&1; then
      fail "[$name] JSON 파싱 실패: $manifest"
      continue
    fi
    m_name=$(jq -r '.name // ""' "$manifest")
    m_version=$(jq -r '.version // ""' "$manifest")
    [[ "$m_name" == "$name" ]] || fail "[$name] $manifest 의 name이 다름: '$m_name'"
    [[ "$m_version" == "$version" ]] || fail "[$name] $manifest 의 version이 다름: '$m_version' (엔트리: '$version')"
    jq -e '(has("author") | not) or (.author | type == "object" and has("name"))' "$manifest" >/dev/null \
      || fail "[$name] $manifest 의 author는 { \"name\": ... } 객체여야 함"
  fi
done < <(jq -r '.plugins[] | [.name, .source, .version] | @tsv' "$MARKETPLACE")

# ── 4. 미등록 플러그인 ────────────────────────────────
for dir in plugins/*/; do
  dir="${dir%/}"
  [[ -d "$dir" ]] || continue
  grep -Fxq "$dir" <<< "$SOURCES" || fail "$dir — marketplace.json에 미등록"
done

# ── 5~6. 루트 플러그인 ────────────────────────────────
if (( HAS_ROOT )) && jq -e 'type == "object"' .claude-plugin/plugin.json >/dev/null 2>&1; then
  ROOT_MANIFEST=".claude-plugin/plugin.json"
  LISTED_SKILLS=$(jq -r '.skills // [] | if type == "array" then .[] else . end' "$ROOT_MANIFEST")
  LISTED_AGENTS=$(jq -r '.agents // [] | if type == "array" then .[] else . end' "$ROOT_MANIFEST")

  while IFS= read -r p; do
    [[ -z "$p" ]] && continue
    [[ "$p" == ./* && -d "$p" ]] || fail "$ROOT_MANIFEST skills: 디렉토리 없음 또는 ./ 누락: $p"
  done <<< "$LISTED_SKILLS"
  while IFS= read -r p; do
    [[ -z "$p" ]] && continue
    [[ "$p" == ./*.md && -f "$p" ]] || fail "$ROOT_MANIFEST agents: .md 파일 없음 또는 ./ 누락: $p"
  done <<< "$LISTED_AGENTS"

  for dir in plugins/*/skills/; do
    [[ -d "$dir" ]] || continue
    grep -Fxq "./$dir" <<< "$LISTED_SKILLS" || fail "$ROOT_MANIFEST skills에 추가 필요: \"./$dir\""
  done
  for file in agents/*.md plugins/*/agents/*.md; do
    [[ -f "$file" ]] || continue
    grep -Fxq "./$file" <<< "$LISTED_AGENTS" || fail "$ROOT_MANIFEST agents에 추가 필요: \"./$file\""
  done

  # 설치 후 작업 디렉토리는 사용자의 프로젝트다. 문서에 설치 루트가 없으면 경로를 찾지 못한다.
  for file in agents/*.md commands/*.md; do
    [[ -f "$file" ]] || continue
    refs=$(grep -oE '`(plugins|data|docs|schemas|agents|commands)/[A-Za-z0-9_./-]+`' "$file" | tr -d '`' | sort -u || true)
    if grep -qE '(^|[^A-Za-z0-9_./-])(plugins|data|docs|schemas)/' "$file" && ! grep -qF '${CLAUDE_PLUGIN_ROOT}' "$file"; then
      fail "$file — 저장소 경로를 쓰지만 \${CLAUDE_PLUGIN_ROOT} 안내가 없음 (agents/sap-fi-consultant.md의 '파일 경로' 줄을 복사)"
    fi
    while IFS= read -r p; do
      [[ -z "$p" || -e "$p" ]] || fail "$file — 없는 경로: $p"
    done <<< "$refs"
  done
fi

echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "플러그인: $PLUGIN_COUNT"
echo "오류: $ERRORS"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

(( ERRORS == 0 ))
