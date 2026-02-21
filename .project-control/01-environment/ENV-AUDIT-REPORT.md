# ENV-AUDIT-001 — Environment Template Enforcement & Continuity

## Old/Duplicate Mistakebook-like Files (Handled)

| File | Action |
|------|--------|
| `.project-control/00-mistakes/global-mistakebook.md` | Merged into canonical; replaced with pointer |
| `.project-control/00-mistakes/atlas-mistakebook.md` | Merged into canonical; replaced with pointer |
| `.project-control/02-regressions/mistake-book.md` | Merged into canonical; replaced with pointer |

## Final Canonical Paths

- **START_HERE:** `.project-control/00-START-HERE.md`
- **ENV_TEMPLATE:** `.project-control/01-environment/ENVIRONMENT-TEMPLATE-V2.md`
- **MISTAKEBOOK:** `.project-control/00-mistakes/MISTAKEBOOK.md`
- **03-runs:** `.project-control/03-runs/`

## Acceptance Proof Outputs

### A) Preflight must pass

```
=== resolved canonical paths ===
START_HERE: .project-control/00-START-HERE.md
ENV_TEMPLATE: .project-control/01-environment/ENVIRONMENT-TEMPLATE-V2.md
MISTAKEBOOK: .project-control/00-mistakes/MISTAKEBOOK.md
03-runs: .project-control/03-runs/

PASS: preflight gate
```

### B) Identity gate must FAIL if TARGET_SERVICE set but IDENTITY_URL missing

```
local_git_sha: e93fd59f5414afcd48a5dcc17f2df0e36af834d5
target_service: oc-bind
identity_url: <empty>
service_git_sha: missing
RESULT: FAIL
FAIL: TARGET_SERVICE is set but IDENTITY_URL is missing
```
Exit code: 1

### C) Identity gate local-only allowed when ALLOW_LOCAL_ONLY=1 and no target service

```
local_git_sha: e93fd59f5414afcd48a5dcc17f2df0e36af834d5
target_service: <empty>
identity_url: <empty>
service_git_sha: missing
RESULT: PASS
```
Exit code: 0

### D) Mistakebook update must FAIL when non-canonical path provided

```
FAIL: non-canonical mistakebook path. Use canonical only:
  .project-control/00-mistakes/MISTAKEBOOK.md
```
Exit code: 1

### E) Mistakebook update must PASS to canonical

```
=== appended to .../MISTAKEBOOK.md ===
...
```
Exit code: 0

### F) Grep — only canonical has real content

```
.project-control/00-mistakes/MISTAKEBOOK.md:1:# Mistake Book (错题本) — Canonical
.project-control/01-environment/ENVIRONMENT-TEMPLATE-V2.md:104:- Use scripts/update_mistakebook.sh...
```
Pointer files contain only the single pointer line; only MISTAKEBOOK.md has substantive entries.
