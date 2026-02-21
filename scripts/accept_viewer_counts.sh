#!/usr/bin/env bash
set -euo pipefail
BASE="https://bg1eym.github.io/atlas-data/out/atlas"
RUN="${1:-atlas-mlv9r111-9892wc}"
echo "=== RUN=$RUN ==="
echo ""
echo "=== items_normalized.json item count ==="
ITEMS_JSON=$(curl -sS "${BASE}/${RUN}/atlas-fetch/items_normalized.json")
ITEM_LEN=$(echo "$ITEMS_JSON" | jq '.items | length')
echo "items.length=$ITEM_LEN"
[ "$ITEM_LEN" -lt 1 ] && { echo "FAIL: items length must be > 0 for this run"; exit 1; }
echo ""
echo "=== civilization/items_civ.json ==="
CIV_JSON=$(curl -sS "${BASE}/${RUN}/civilization/items_civ.json" 2>/dev/null || echo '{"items":[]}')
CIV_LEN=$(echo "$CIV_JSON" | jq '.items | length')
echo "items_civ.items.length=$CIV_LEN"
echo ""
echo "=== civilization/aggregates.json civ_tag_total ==="
AGG_JSON=$(curl -sS "${BASE}/${RUN}/civilization/aggregates.json" 2>/dev/null || echo '{"counts_by_tag":{}}')
CIV_TAG_TOTAL=$(echo "$AGG_JSON" | jq '[.counts_by_tag[]?] | add // 0')
echo "sum(counts_by_tag)=$CIV_TAG_TOTAL"
CIV_COUNT=$CIV_LEN
[ "$CIV_LEN" -eq 0 ] && CIV_COUNT=$CIV_TAG_TOTAL
[ "$CIV_COUNT" -lt 1 ] && { echo "FAIL: civilization count must be > 0 for this run"; exit 1; }
echo ""
echo "OK: item_count=$ITEM_LEN civ_count=$CIV_COUNT"
