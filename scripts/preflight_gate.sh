#!/usr/bin/env bash
set -euo pipefail
ROOT="${PCK_ROOT:-$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)}"
cd "$ROOT"
PC=".project-control"
CANONICAL_MISTAKEBOOK="${PC}/00-mistakes/MISTAKEBOOK.md"
echo "=== resolved canonical paths ==="
echo "START_HERE: ${PC}/00-START-HERE.md"
echo "ENV_TEMPLATE: ${PC}/01-environment/ENVIRONMENT-TEMPLATE-V2.md"
echo "MISTAKEBOOK: ${CANONICAL_MISTAKEBOOK}"
echo "03-runs: ${PC}/03-runs/"
echo ""
FAIL=0
[ ! -f "${PC}/00-START-HERE.md" ] && { echo "FAIL: ${PC}/00-START-HERE.md missing"; FAIL=1; }
[ ! -f "${PC}/01-environment/ENVIRONMENT-TEMPLATE-V2.md" ] && { echo "FAIL: ${PC}/01-environment/ENVIRONMENT-TEMPLATE-V2.md missing"; FAIL=1; }
[ ! -f "${CANONICAL_MISTAKEBOOK}" ] && { echo "FAIL: ${CANONICAL_MISTAKEBOOK} missing"; FAIL=1; }
[ ! -d "${PC}/03-runs" ] && { echo "FAIL: ${PC}/03-runs missing"; FAIL=1; }
SEARCH_DIRS="$PC"
[ -d "docs" ] && SEARCH_DIRS="$SEARCH_DIRS docs"
PTR_LINE="→ Canonical: .project-control/00-mistakes/MISTAKEBOOK.md"
for f in $(find $SEARCH_DIRS -type f 2>/dev/null | grep -iE "mistakebook|global-mistakebook|错题本|lessons" || true); do
  [ ! -f "$f" ] && continue
  [[ "$f" == "${PC}/00-mistakes/MISTAKEBOOK.md" ]] && continue
  content=$(cat "$f" | tr -d '\n\r' | sed 's/^[[:space:]]*//;s/[[:space:]]*$//')
  if [ "$content" != "$PTR_LINE" ]; then
    echo "FAIL: non-canonical mistakebook with content: $f"
    FAIL=1
  fi
done
[ $FAIL -eq 1 ] && exit 1
echo "PASS: preflight gate"
