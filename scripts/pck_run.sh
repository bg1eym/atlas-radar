#!/usr/bin/env bash
set -euo pipefail
ROOT="${PCK_ROOT:-$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)}"
cd "$ROOT"
PCK_ID="${1:?PCK-ID required}"
TARGET_SVC="${2:-}"
IDENTITY_URL="${3:-}"
PC=".project-control"
LOCKS="${PC}/locks"
RUNS="${PC}/03-runs"
REPO_NAME=$(basename "$ROOT")
LOCAL_SHA=$(git rev-parse HEAD 2>/dev/null || echo "norepo")
BRANCH=$(git rev-parse --abbrev-ref HEAD 2>/dev/null || echo "unknown")
TS_UTC=$(date -u +"%Y-%m-%dT%H:%M:%SZ")
TS_FILE=$(date -u +"%Y%m%dT%H%M%SZ")
export TARGET_SERVICE="$TARGET_SVC"
export IDENTITY_URL
if [ -n "$TARGET_SVC" ] && [ -z "$IDENTITY_URL" ]; then
  echo "=========================================="
  echo "FAIL: TARGET_SERVICE=$TARGET_SVC but IDENTITY_URL empty"
  echo "Run: npm run pck -- $PCK_ID $TARGET_SVC <identity-url>"
  echo "=========================================="
  exit 1
fi
if [ -z "$TARGET_SVC" ]; then
  if [ "${ALLOW_LOCAL_ONLY:-0}" != "1" ]; then
    echo "=========================================="
    echo "FAIL: TARGET_SERVICE empty and ALLOW_LOCAL_ONLY not set"
    echo "Set ALLOW_LOCAL_ONLY=1 for local-only work, or provide TARGET_SERVICE+IDENTITY_URL"
    echo "=========================================="
    exit 1
  fi
  export ALLOW_LOCAL_ONLY=1
fi
bash "$ROOT/scripts/preflight_gate.sh" || exit 1
IDENTITY_OUT=$(mktemp)
trap "rm -f $IDENTITY_OUT" EXIT
bash "$ROOT/scripts/accept_identity.sh" 2>&1 | tee "$IDENTITY_OUT" || true
if ! grep -q "RESULT: PASS" "$IDENTITY_OUT"; then
  echo "=========================================="
  echo "FAIL: Identity gate did not PASS"
  echo "=========================================="
  exit 1
fi
if [ -n "$IDENTITY_URL" ]; then
  RAW_JSON=$(curl -sS --max-time 10 "$IDENTITY_URL" 2>/dev/null || echo "{}")
  SVC_SHA=$(echo "$RAW_JSON" | jq -r '.git_sha // empty' 2>/dev/null || echo "")
else
  RAW_JSON="{}"
  SVC_SHA="$LOCAL_SHA"
fi
LATEST_PCK=$(ls -t "$RUNS"/PCK-*.md 2>/dev/null | head -1 || true)
if [ -z "$LATEST_PCK" ]; then
  echo "=========================================="
  echo "FAIL: No PCK report found in $RUNS"
  echo "Create initial report before running pck"
  echo "=========================================="
  exit 1
fi
mkdir -p "$LOCKS"
LOCK_FILE="$LOCKS/${TS_FILE}.json"
LOCK_JSON=$(jq -n \
  --arg repo "$REPO_NAME" \
  --arg local_sha "$LOCAL_SHA" \
  --arg branch "$BRANCH" \
  --arg ts "$TS_UTC" \
  --arg target "$TARGET_SVC" \
  --arg identity "$IDENTITY_URL" \
  --arg raw "$RAW_JSON" \
  --arg svc_sha "$SVC_SHA" \
  --arg result "PASS" \
  '{
    repo: $repo,
    local_git_sha: $local_sha,
    branch: $branch,
    timestamp_utc: $ts,
    target_service: $target,
    identity_url: $identity,
    identity_raw: $raw,
    service_git_sha: $svc_sha,
    result: $result
  }')
echo "$LOCK_JSON" > "$LOCK_FILE"
REPORT_FILE="$RUNS/${PCK_ID}-$(date -u +%Y%m%d).md"
if [ ! -f "$REPORT_FILE" ]; then
  PREV_NAME=$(basename "$LATEST_PCK" .md)
  echo "# $PCK_ID

## [Inherited State from Previous Iteration]

Previous PCK: $PREV_NAME
Reference: [$PREV_NAME]($(basename "$LATEST_PCK"))

## [Deterministic Facts]

\`\`\`json
$LOCK_JSON
\`\`\`

## [Scope]

## [Deliverables]

## [Acceptance]
" > "$REPORT_FILE"
fi
if ! grep -q "Inherited State from Previous Iteration" "$REPORT_FILE"; then
  echo "=========================================="
  echo "FAIL: Report $REPORT_FILE missing Inherited State section"
  echo "=========================================="
  exit 1
fi
if [ -n "$TARGET_SVC" ] && [ "${REQUIRE_MISTAKEBOOK:-0}" = "1" ]; then
  MB="$PC/00-mistakes/MISTAKEBOOK.md"
  LAST_ENTRY_TS=$(grep -E "^## Entry" "$MB" 2>/dev/null | tail -1 || true)
  if [ -z "$LAST_ENTRY_TS" ]; then
    echo "=========================================="
    echo "FAIL: Mistakebook has no entries; add entry for deployment/identity"
    echo "bash scripts/update_mistakebook.sh \"\" \"symptom\" \"root\" \"why\" \"guard\""
    echo "=========================================="
    exit 1
  fi
fi
head -20 "$ROOT/.project-control/01-environment/ENVIRONMENT-TEMPLATE-V2.md"
echo ""
echo "Lock: $LOCK_FILE"
echo "Report: $REPORT_FILE"
echo "PASS: pck_run gate complete"
