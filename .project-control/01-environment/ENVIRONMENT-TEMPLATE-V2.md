# Environment Template V2 — PCK Baseline

Default baseline for ALL future projects. Atlas, agent work, UI work, publishing pipelines must use this template.

**Preflight Required:** Run `npm run pck -- PCK-ID TARGET_SERVICE IDENTITY_URL` BEFORE any coding. Single entry point; pre-push hook enforces.

---

## Task Header Snippet (copy into every PCK)

```
PCK ID: [e.g. PCK-v3-ENV-AUDIT-001]
Target service: [service_name / TARGET_SERVICE]
IDENTITY_URL: [e.g. https://.../identity or empty if local-only]
Previous PCK reference: [ID of prior iteration]
Deterministic Facts:
- [fact 1]
- [fact 2]
```

---

## [Iteration Lock]

Target Service:
- service_name:
- env:
- endpoint:
- tg_bot_name:
- public_base_url:

Runtime Identity (must be returned by service):
- git_sha:
- build_time_utc:
- instance_id:
- config_fingerprint:

Local Expectation:
- expected_git_sha:
- current_repo_head:
- lock_timestamp_utc:

Rules:
- If git_sha != current_repo_head → STOP.
- If service does not expose identity fields → STOP.
- If public_base_url mismatch → STOP.
- No feature work allowed before identity passes.

---

## [Inherited State from Previous Iteration]

- Previous PCK ID:
- Previous git_sha:
- Verified public run_id:
- Verified data metrics:
- Open issues:
- Mistakes recorded:

Rules:
- If missing → STOP.
- Every task must reference previous PCK ID.
- Every task must list deterministic facts discovered earlier.

---

## [Deterministic Facts Verified]

Each fact must:
- Include raw command used
- Include actual output
- Be reproducible

Example format:

Command:
```
curl -sS $BASE/latest.json
```

Output:
```
{"run_id":"atlas-mlv9r111-9892wc",...}
```

Interpretation:
latest.json unchanged across multiple /atlas today calls.

Rules:
- No assumptions allowed.
- If fact cannot be reproduced → mark as unverified.

---

## [Mandatory Mistakebook Discipline]

Rules:
- Any repeated failure (deployment mismatch, caching illusion, TS build failure, etc.) must be logged.
- Each entry must contain:
  - Symptom
  - Root cause
  - Why previous process failed to catch it
  - New guard added
- Use scripts/update_mistakebook.sh to append entries.
- Canonical only: .project-control/00-mistakes/MISTAKEBOOK.md (no parallel books)

---

## [Hard Policy]

- Feature development is forbidden unless accept_identity.sh passes.
- If deployment mismatch is detected, fix deployment before touching code.
- Any skipped Identity Gate must be logged as a process violation.
- Iteration without inherited state is invalid.
- No functional work before identity verification.

---

## Required Scripts

| Script | Purpose |
|--------|---------|
| scripts/accept_identity.sh | Fetch runtime identity; compare with local git HEAD; exit non-zero if mismatch |
| scripts/iteration_lock.sh | Record iteration lock snapshot to .project-control/locks/ |
| scripts/update_mistakebook.sh | Append structured mistake entry |

All scripts: non-interactive, print raw outputs, exit non-zero on violation.
