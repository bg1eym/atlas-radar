#!/usr/bin/env bash
set -euo pipefail
ROOT="${PCK_ROOT:-$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)}"
cd "$ROOT"
LOCAL_SHA=$(git rev-parse HEAD 2>/dev/null || echo "norepo")
TARGET_SVC="${TARGET_SERVICE:-}"
IDENTITY="${IDENTITY_URL:-}"
SVC_SHA="missing"
echo "local_git_sha: $LOCAL_SHA"
echo "target_service: ${TARGET_SVC:-<empty>}"
echo "identity_url: ${IDENTITY:-<empty>}"
if [ -n "$TARGET_SVC" ] && [ -z "$IDENTITY" ]; then
  echo "service_git_sha: $SVC_SHA"
  echo "RESULT: FAIL"
  echo "FAIL: TARGET_SERVICE is set but IDENTITY_URL is missing"
  exit 1
fi
if [ -z "$IDENTITY" ]; then
  if [ "${ALLOW_LOCAL_ONLY:-0}" != "1" ] || [ -n "$TARGET_SVC" ]; then
    echo "service_git_sha: $SVC_SHA"
    echo "RESULT: FAIL"
    echo "FAIL: IDENTITY_URL required unless ALLOW_LOCAL_ONLY=1 and TARGET_SERVICE is empty"
    exit 1
  fi
  echo "service_git_sha: $SVC_SHA"
  echo "RESULT: PASS"
  exit 0
fi
BODY=$(curl -sS --max-time 10 "$IDENTITY" 2>/dev/null || echo "{}")
SVC_SHA=$(echo "$BODY" | jq -r '.git_sha // .sha // .build_sha // empty' 2>/dev/null || echo "")
echo "service_git_sha: ${SVC_SHA:-missing}"
if [ -z "$SVC_SHA" ]; then
  echo "RESULT: FAIL"
  echo "FAIL: service does not expose git_sha"
  exit 1
fi
if [ "$LOCAL_SHA" != "$SVC_SHA" ]; then
  echo "RESULT: FAIL"
  echo "FAIL: git_sha mismatch"
  exit 1
fi
echo "RESULT: PASS"
