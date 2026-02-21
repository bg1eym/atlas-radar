#!/usr/bin/env bash
set -euo pipefail
ROOT="${PCK_ROOT:-$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)}"
cd "$ROOT"
LOCK_DIR="${ROOT}/.project-control/locks"
mkdir -p "$LOCK_DIR"
TS=$(date -u +"%Y%m%dT%H%M%SZ")
LOCK_FILE="${LOCK_DIR}/${TS}.json"
GIT_SHA=$(git rev-parse HEAD 2>/dev/null || echo "norepo")
GIT_SHORT=$(git rev-parse --short HEAD 2>/dev/null || echo "norepo")
PCK_ID="${PCK_ID:-unknown}"
cat > "$LOCK_FILE" << EOF
{
  "lock_timestamp_utc": "$(date -u +"%Y-%m-%dT%H:%M:%SZ")",
  "pck_id": "$PCK_ID",
  "git_sha": "$GIT_SHA",
  "git_short": "$GIT_SHORT",
  "current_repo_head": "$GIT_SHA",
  "identity_url": "${IDENTITY_URL:-}"
}
EOF
echo "=== lock written ==="
echo "$LOCK_FILE"
cat "$LOCK_FILE"
echo ""
