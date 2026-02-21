#!/usr/bin/env bash
set -euo pipefail
ROOT="${PCK_ROOT:-$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)}"
CANONICAL_REL=".project-control/00-mistakes/MISTAKEBOOK.md"
CANONICAL_ABS="${ROOT}/${CANONICAL_REL}"
MISTAKEBOOK="${1:-}"
[ -z "$MISTAKEBOOK" ] && MISTAKEBOOK="$CANONICAL_ABS"
# Guard: non-canonical path must FAIL
if [ -n "${1:-}" ]; then
  GIVEN_ABS=$(cd "$ROOT" && python3 -c "import os; print(os.path.abspath(os.path.normpath('$1')))" 2>/dev/null || echo "$ROOT/$1")
  if [ "$GIVEN_ABS" != "$CANONICAL_ABS" ]; then
    echo "FAIL: non-canonical mistakebook path. Use canonical only:"
    echo "  .project-control/00-mistakes/MISTAKEBOOK.md"
    exit 1
  fi
fi
MISTAKEBOOK="$CANONICAL_ABS"
SYMPTOM="${2:-}"
ROOT_CAUSE="${3:-}"
WHY_PREVIOUS="${4:-}"
NEW_GUARD="${5:-}"
mkdir -p "$(dirname "$MISTAKEBOOK")"
[ ! -f "$MISTAKEBOOK" ] && echo -e "# Mistake Book (Canonical)\n\n---\n" > "$MISTAKEBOOK"
TS=$(date -u +"%Y-%m-%dT%H:%M:%SZ")
ENTRY="
## Entry — $TS

| Field | Content |
|-------|---------|
| Symptom | $SYMPTOM |
| Root cause | $ROOT_CAUSE |
| Why previous process failed to catch it | $WHY_PREVIOUS |
| New guard added | $NEW_GUARD |

---
"
echo "$ENTRY" >> "$MISTAKEBOOK"
echo "=== appended to $MISTAKEBOOK ==="
tail -20 "$MISTAKEBOOK"
