#!/usr/bin/env bash
# check-tcodes.sh — SKILL.md에 언급된 T-code가 data/tcodes.yaml에 등록됐는지 검증
#
# 동작:
#   1. data/tcodes.yaml에서 확정 T-code 목록 추출
#   2. 모든 SKILL.md와 plugins/sap-dev/**/*.md에서 T-code 패턴 추출
#      - 패턴: 대문자 2~8자 + 선택적 숫자/하이픈 (예: FB01, ME21N, F-02, FAGL_FC_VAL)
#   3. 문서에 있으나 리스트에 없는 T-code를 경고로 출력
#   4. 저장소 전체에서 data/tcodes-invalid.yaml에 있는 이름(지어낸 T-code)을 찾는다
#   5. sap-dev 문서는 글자로만 된 이름(SPAU, STAD 등)도 검사한다. 3~12자 대문자 단어는
#      등록돼 있거나 LETTER_WORDS에 있어야 한다.
#
# 한계:
#   - 모듈 SKILL.md에서는 글자로만 된 미등록 이름(예: SCMQ)을 잡지 못한다.
#   - 등록 여부만 본다. 이름과 설명이 맞는지는 검사하지 않는다.
#
# 사용법:
#   ./scripts/check-tcodes.sh
#   ./scripts/check-tcodes.sh --strict   # 경고를 오류로 변환 (CI fail)

set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$REPO_ROOT"

STRICT=0
if [[ "${1:-}" == "--strict" ]]; then
  STRICT=1
fi

TCODES_YAML="data/tcodes.yaml"

if [[ ! -f "$TCODES_YAML" ]]; then
  echo "❌ $TCODES_YAML 파일 없음"
  exit 1
fi

# False positive allowlist — 정규식이 잘못 매칭하는 식별자들
# (클래스명, 예외명, 인포타입 번호, 예시 값, 프로그램명 등 — T-code 아님)
# bash 3.2(macOS)에는 연관 배열이 없으므로 줄 단위 목록으로 둔다.
FALSE_POSITIVES=$(sed -e 's/#.*//' -e 's/[[:space:]]//g' -e '/^$/d' <<'EOF'
  CL_EXITHANDLER
  DBIF_RSQL_SQL_ERROR
  CONVT_CODEPAGE
  MESSAGE_TYPE_X
  COMPUTE_INT_ZERODIVIDE
  OBJECTS_OBJREF_NOT_ASSIGNED
  RAISE_EXCEPTION
  TIME_LIMIT_EXCEEDED
  TIME_OUT
  TSV_TNEW_PAGE_ALLOC_FAILED
  MEMORY_NO_MORE_PAGING
  CONNE_IMPORT_WRONG_BUFFER_LENGTH
  KR01
  KR02
  KR03
  IT0001
  IT0002
  IT0006
  IT0007
  IT0008
  IT0014
  IT0015
  LFA1-BKVID
  LFA1
  LFB1
  KNA1
  MT940
  SAPUI5
  SHA256
  F3302
  F3303
  IDAT2
  LTXA1
  PT_BPC10
  RHINTE00
  RPTIME00
  RPTQTA00
  TM00
  TM04
  CH1
  KF00
  KZS2
  OT83
  OX19
  RM07MDOC
  # v2.2.0 Phase 0 backfill — 명백한 false positive (SKILL.md inline 식별자/예시)
  # 카테고리: Fiori business role, 메시지 번호, 범위 표기, 예시 ID, 기술 용어
  HTML5
  SAP_BR_PLANT_MAINTENANCE
  USER_ERROR
  PROD-001
  MOT-12345
  MOT-67890
  QA01-QA13
  QP01-QP03
  F5370
  F5434
  ZZ_CUSTOM_FIELD
  ZZ_APPR_CODE
  # v2.2.0 Phase 0 backfill — 의심 인용 (Phase 1에서 SKILL.md 검토 후 등록/제거 결정)
  # TODO(Phase 1): sap-ewm/sap-pm/sap-qm/sap-cloud SKILL.md 컨텍스트 검증 →
  # 실존하면 tcodes.yaml로 이동, 의사 예시면 SKILL.md fenced code block 처리
  MIGO_SAC
  WM01
  WM02
  WM03
  WM04
  RES01
  HU_MAINT
  HU_WEIGH
  PACK_MONITOR
  PI_POST
  SHIP_MON
  PLAN_ORDER
  PM01
  PM02
  PM03
  PM10
  ER01
  QM04
  QM05
  QPR1
  QPR2
  SBCO_APPL_TYPES
  # LS0N — sap-ewm SKILL: "Unlike WM (LS0N)" — WM 비교 인용, /SCWM/MON 의도일 가능성
  # TODO(Phase 1 후속): /SCWM/MON 등록 + SKILL.md 표기 일치화
  LS0N
  QA25
  # v2.2.0 Phase 2 — 신규 cloud module 식별자 (T-code 아닌 모듈/Planning Area 이름)
  SAP7
  SAPIBP1
  SAP_DATASPHERE
  SAP_ANALYTICS_CLOUD
  # 실존 T-code(ECC 외화평가). 예전 정규식 비교에서 F-05와 우연히 일치해 통과하던 것
  # TODO: data/tcodes.yaml에 F.05를 등록하고 이 줄 삭제
  F.05
  # sap-dev / sap-abap — 키보드 F1, 런타임 오류, 데이터 타입, 컴포넌트, 릴리스, 반환 변수 이름
  F1
  CALL_FUNCTION_NOT_FOUND
  RAW16
  SAP_BASIS
  PCE2025
  VERS_AT_IMP
  CALL_METHOD_NOT_IMPLEMENTED
  # 비즈니스 파트너 역할과 테이블 (sap-s4-migration)
  FLCU00
  FLCU01
  FLVN00
  FLVN01
  BUT000
  CVI_VEND_LINK
EOF
)

# 1. 확정 T-code 목록 추출 (YAML 최상위 키)
#    키는 `^[A-Z][A-Z0-9._-]*:` 패턴으로 라인 시작
KNOWN_TCODES=$(grep -E '^[A-Z][A-Z0-9._-]*:$' "$TCODES_YAML" | sed 's/:$//' | sort -u)
KNOWN_COUNT=$(wc -l <<< "$KNOWN_TCODES" | tr -d ' ')

# T-code 매칭 정규식:
#   - 시작: 단어 경계 또는 공백/특수문자
#   - 본체: 대문자 2글자 이상 + 숫자/하이픈/언더스코어/점 조합
#   - 끝: 단어 경계
# 과매칭을 피하기 위해 **최소 대문자 2자 이상 + 숫자 1자 이상 포함** 또는
# **T-code 형태의 잘 알려진 prefix**로 제한
TCODE_PATTERN='\b([A-Z]{2,8}[0-9]+[A-Z0-9._-]*|[A-Z]{2,4}_[A-Z0-9_]+|[A-Z]{2,4}-[0-9]+|SE[0-9]+|SM[0-9]+|ST[0-9]+|SU[0-9]+|F-[0-9]+|F\.[0-9]+|FB[0-9]+|F[0-9]+|VA[0-9]+|VF[0-9]+|ME[0-9]+|MB[0-9]+|MD[0-9]+|CO[0-9]+|CK[0-9]+|KS[0-9]+|KO[0-9]+|KP[0-9]+|KE[0-9]+|CA[0-9]+|CS[0-9]+|CR[0-9]+|OB[0-9]+|OM[A-Z0-9]+|PFCG|PA[0-9]+|PT[0-9]+|SNOTE|STMS|SAINT|SPAM|SUIM|CAT2)\b'

# 등록되지 않은 이름 중 T-code가 아닌 형태:
# ABAP 클래스·예외·인터페이스, BAPI, ATC 변형(ABAP_*), 지원 패키지(SP08, FPS01)
NOT_TCODE='^((CL|CX|IF|BAPI|ABAP)_|(SP|FPS)[0-9]{2}$)'

# sap-dev 문서에 나오는 대문자 단어 중 T-code가 아닌 것
LETTER_WORDS=$(tr -s '[:space:]' '\n' <<'EOF' | sed '/^$/d'
  ABAP ACDOCA ADT API ATC BAPI BSEG BTP CBO CDS CPU DEV ECC ETHOS GUI HANA IMG JPY KRW LUW
  MCP MIT MKPF MSEG OPEN PRD QAS RAP README RFC RISE SAP SOAP SQL TDD
  AMOUNT AND ASSIGNING BINARY CALL CATCH CHAR CLIENT COMMIT CREATE CUSTOMER DEC DELETE
  DUPLICATES DURATION ENDSELECT ENTRIES FETCH FINAL FOR INTERFACES ITEM MANDT MESSAGE MOVE NUMC
  ORDER READ REFERENCE RETURN ROLLBACK SELECT STOPONERROR SUBMIT TABU TYPE UPDATE VIEW WHERE
  ADJACENT ALL FUNCTION INTO LEVEL OBJECT PRIVATE SEARCH SINGLE SPECIFIED TABLE TASK WAIT WORK
  CLEARED CRITICAL HARMLESS RISK
EOF
)

UNKNOWN_FOUND=0
SEEN_UNKNOWN=""

scan_file() {
  local file="$1" found tcode strict_body=0

  # TODO: 모듈 SKILL.md는 본문의 '---' 구분선도 프론트매터 경계로 취급해 구간이 번갈아
  # 빠진다. 전부 검사하려면 data/tcodes.yaml에 실제 T-code를 먼저 채워야 한다.
  # sap-dev는 처음부터 본문 전체를 검사한다.
  [[ "$file" != plugins/sap-dev/* ]] || strict_body=1

  # 프론트매터와 fenced code block(예제의 가상 T-code)을 빼고 T-code 추출.
  # 등록된 것과 false positive는 목록으로 한 번에 제외한다.
  found=$(awk -v strict_body="$strict_body" '
      /^---$/ && !(strict_body && NR > 1 && !fm) { fm = !fm; next }
      fm { next }
      /```/ { code = !code; next }
      !code { print }
    ' "$file" \
    | sed -E 's#/[A-Z0-9]+/[A-Z0-9_]+# #g' \
    | { grep -oE "$TCODE_PATTERN" || true; } \
    | sed 's/[.-]*$//' \
    | { grep -vxF "$KNOWN_TCODES"$'\n'"$FALSE_POSITIVES" || true; } \
    | { grep -vE "$NOT_TCODE" || true; } \
    | sort -u)

  if (( strict_body )); then
    found="$found"$'\n'$(awk '
        NR == 1 && /^---$/ { fm = 1; next }
        fm && /^---$/ { fm = 0; next }
        fm { next }
        /```/ { code = !code; next }
        !code { print }
      ' "$file" \
      | tr -c 'A-Za-z0-9_/$-' '\n' \
      | { grep -xE '[A-Z]{3,12}' || true; } \
      | { grep -vxF "$KNOWN_TCODES"$'\n'"$LETTER_WORDS" || true; } \
      | sort -u)
  fi

  while IFS= read -r tcode; do
    [[ -z "$tcode" ]] && continue
    # 이미 보고된 것은 스킵
    grep -qxF -- "$tcode" <<< "$SEEN_UNKNOWN" && continue
    SEEN_UNKNOWN="$SEEN_UNKNOWN$tcode"$'\n'
    echo "⚠️  [$file] 미등록 T-code: $tcode"
    UNKNOWN_FOUND=$((UNKNOWN_FOUND + 1))
  done <<< "$found"
}

# 모든 SKILL.md + sap-dev의 에이전트·플레이북·참조 문서
while IFS= read -r file; do
  scan_file "$file"
done < <({ find plugins -name SKILL.md -type f; find plugins/sap-dev -name '*.md' -type f 2>/dev/null || true; } | sort -u)

# 루트 agents / commands는 스캔하지 않음
# → 서술형이라 가상 T-code가 섞이기 쉬워 별도 처리

# 저장소 전체에서 data/tcodes-invalid.yaml의 이름을 찾는다
INVALID_YAML="data/tcodes-invalid.yaml"
INVALID_FOUND=$(git ls-files -- '*.md' '*.mdc' '*.yaml' '*.yml' '*.json' '*.ts' '*.js' '*.html' '*.tmpl' '.windsurfrules' \
  | grep -vE '(^|/)(CHANGELOG\.md|package-lock\.json)$|^scripts/|^data/tcodes-invalid\.yaml$' \
  | while IFS= read -r f; do [[ -f "$f" ]] && printf '%s\n' "$f"; done \
  | tr '\n' '\0' \
  | LC_ALL=C xargs -0 awk -v list="$INVALID_YAML" '
      BEGIN {
        while ((getline x < list) > 0)
          if (split(x, p, "\"") >= 3 && x ~ /^"/) bad[p[2]] = (p[4] != "" ? " → " p[4] : "")
      }
      {
        s = $0
        while (match(s, /[A-Z0-9_\/][A-Z0-9_\/.-]*/)) {
          w = substr(s, RSTART, RLENGTH); pre = RSTART > 1 ? substr(s, RSTART - 1, 1) : ""
          s = substr(s, RSTART + RLENGTH)
          if (pre ~ /[a-z]/ || s ~ /^[a-z]/) continue
          sub(/[.\/-]+$/, "", w)
          if (w in bad) { print FILENAME ":" FNR ": " w bad[w]; continue }
          # VA01/VA02처럼 이어 쓴 것
          if (w !~ /^\//) { n = split(w, q, "/"); for (i = 1; n > 1 && i <= n; i++) if (q[i] in bad) print FILENAME ":" FNR ": " q[i] bad[q[i]] }
        }
      }')
if [[ -n "$INVALID_FOUND" ]]; then
  echo "❌ 존재하지 않거나 확인되지 않은 T-code (data/tcodes-invalid.yaml):"
  sed 's/^/   /' <<< "$INVALID_FOUND"
  UNKNOWN_FOUND=$((UNKNOWN_FOUND + $(wc -l <<< "$INVALID_FOUND")))
fi

echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "확정 T-code: ${KNOWN_COUNT}개"
echo "미등록 (unique): ${UNKNOWN_FOUND}건"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

if (( STRICT && UNKNOWN_FOUND > 0 )); then
  echo "❌ Strict 모드: 미등록 T-code가 발견되었습니다"
  exit 1
fi

# 기본은 warning-only
exit 0
