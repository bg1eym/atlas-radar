# PCK-CONTROL-LOCK-001 — Iteration Memory + Identity Gate Non-Bypassable

**Date:** 2026-02-21

## [Inherited State from Previous Iteration]

Previous PCK: PCK-ATLAS-012
Reference: [PCK-ATLAS-012](PCK-ATLAS-012-20260221.md)

## Why We Failed Before

- Deployment mismatch: local PASS, doc PASS, but TG still running old oc-bind
- Identity gate was bypassable (local-only PASS without real service verification)
- No single entry point; developers could run build/dev without preflight
- Pre-push did not enforce lock or iteration continuity

## What Is Now Enforced

- **Single entry point:** `npm run pck -- PCK-ID TARGET_SERVICE IDENTITY_URL`
- **Identity:** TARGET_SERVICE set => IDENTITY_URL mandatory; local-only requires ALLOW_LOCAL_ONLY=1
- **Pre-push hook:** Blocks if no lock from last 60min or report missing Inherited State
- **Iteration continuity:** New report must reference previous PCK
- **Deterministic facts:** Lock file + report block with repo, git_sha, identity, result

## [Deterministic Facts]

```json
{
  "repo": "atlas-radar",
  "local_git_sha": "<from lock>",
  "branch": "<from lock>",
  "timestamp_utc": "<from lock>",
  "target_service": "oc-bind",
  "identity_url": "http://...",
  "service_git_sha": "<from identity>",
  "result": "PASS"
}
```

## Acceptance Commands

### AT1. Identity mismatch blocks

```bash
MOCK_GIT_SHA=0000000000000000000000000000000000000000 npm run mock:identity &
sleep 2
npm run pck -- PCK-CONTROL-LOCK-001 oc-bind http://localhost:3848/identity
```

Expected: exit non-zero, FAIL: git_sha mismatch

### AT2. Missing IDENTITY_URL blocks when TARGET_SERVICE set

```bash
npm run pck -- PCK-CONTROL-LOCK-001 oc-bind ""
```

Expected: FAIL: IDENTITY_URL empty

### AT3. Push blocked without lock

```bash
bash scripts/enable_githooks.sh
echo "x" >> README.md
git add README.md && git commit -m "test"
git push
```

Expected: pre-push hook blocks (no recent lock)

### AT4. Iteration continuity enforced

Remove "Inherited State from Previous Iteration" from report, run `npm run pck:verify` (or pck).
Expected: FAIL (report missing section)

### AT5. Mistakebook required when REQUIRE_MISTAKEBOOK=1

```bash
REQUIRE_MISTAKEBOOK=1 npm run pck -- PCK-X oc-bind http://localhost:3847/identity
```

If no recent mistakebook entry: FAIL

## Sample PASS Output

```
=== resolved canonical paths ===
...
PASS: preflight gate
local_git_sha: <sha>
...
RESULT: PASS
Lock: .project-control/locks/<ts>.json
Report: .project-control/03-runs/PCK-CONTROL-LOCK-001-20260221.md
PASS: pck_run gate complete
```

## Sample FAIL Output (identity mismatch)

```
FAIL: git_sha mismatch
RESULT: FAIL
==========================================
FAIL: Identity gate did not PASS
==========================================
```
