#!/usr/bin/env bash
set -euo pipefail
BASE="https://bg1eym.github.io/atlas-data/out/atlas"
echo "=== latest.json ==="
LATEST=$(curl -sS "${BASE}/latest.json")
echo "$LATEST"
RUN=$(echo "$LATEST" | jq -r '.run_id // empty')
[ -z "$RUN" ] && { echo "FAIL: latest.json missing run_id"; exit 1; }
echo ""
echo "=== index.json ==="
INDEX=$(curl -sS "${BASE}/index.json")
echo "$INDEX"
if echo "$INDEX" | jq -e 'type == "array"' >/dev/null 2>&1; then
  IDX=$(echo "$INDEX" | jq -r --arg r "$RUN" 'index($r) // "missing"')
else
  IDX=$(echo "$INDEX" | jq -r --arg r "$RUN" 'if (.runs // []) | map(select(.run_id == $r or . == $r)) | length > 0 then "ok" else "missing" end')
fi
[ "$IDX" = "missing" ] && { echo "FAIL: index.json does not contain run_id $RUN"; exit 1; }
echo ""
echo "=== run_id=$RUN ==="
echo "OK: latest.json and index.json valid"
