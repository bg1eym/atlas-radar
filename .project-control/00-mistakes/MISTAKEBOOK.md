# Mistake Book (错题本) — Canonical

Single source of truth. All mistake entries must be appended here.

---

## Entry — 2026-02-21 (deployment mismatch)

| Field | Content |
|-------|---------|
| Symptom | Deployment mismatch: gateway runs old build; changes not reflected |
| Root cause | No identity verification before feature work; service not restarted after deploy |
| Why previous process failed to catch it | No mandatory accept_identity gate; no comparison of service git_sha vs local |
| New guard added | accept_identity.sh; ENVIRONMENT-TEMPLATE-V2 Hard Policy |

---

## Entry — 2026-02-21 (TS syntax .svelte)

| Field | Content |
|-------|---------|
| Symptom | TS syntax in .svelte breaks build (as number, (x: any)) |
| Root cause | Script tag without lang=ts; build uses plain JS parser |
| Why previous process failed to catch it | No pre-build identity gate; changes merged without full build |
| New guard added | Use Number(x) not (x as number) in .svelte |

---

## Entry — 2026-02-21 (curl pipe)

| Field | Content |
|-------|---------|
| Symptom | curl | head causes exit 56 broken pipe |
| Root cause | head closes pipe; curl gets SIGPIPE |
| Why previous process failed to catch it | Misinterpreted as API failure |
| New guard added | Use curl -o file && head file when needed |

---

## Entry — index.json sidebar item_count

| Field | Content |
|-------|---------|
| Symptom | Sidebar shows "0 items" when data has items |
| Root cause | index.json is array of run_id strings; no item_count meta; sidebar defaulted missing to 0 |
| Why previous process failed to catch it | No deterministic facts verification |
| New guard added | For selected run use loaded items.length; for others show "—"; never default missing to 0 |

---

## Entry — Civilization structural_count

| Field | Content |
|-------|---------|
| Symptom | "CIVILIZATION 0" when counts_by_tag non-zero |
| Root cause | Panel count bound to structural_count (score≥7) only |
| Why previous process failed to catch it | Metric choice not documented |
| New guard added | Main count = civ_item_count or civ_tag_total; structural shown separately |

---

## Entry 1 — ATLAS-001: Radar 残留

| Field | Content |
|-------|---------|
| Symptom | TG /atlas help、NL 输入仍出现 radar 相关文案；/radar schedule 仍路由到 atlas_run |
| Root cause | RUN_KEYWORDS 含 "atlas radar"；/radar 路由未显式停用 |
| Why previous process failed to catch it | No regression grep for forbidden strings |
| New guard added | RG-ATLAS-001-no-radar-strings.sh |

---

## Entry 2 — ATLAS-002: build fingerprint

| Field | Content |
|-------|---------|
| Symptom | preflight/regress 全通过，但 TG 回复未变；无法确认 gateway 实际加载的代码版本 |
| Root cause | Gateway 可能启动于变更前；无 build fingerprint 无法验证 |
| Why previous process failed to catch it | No fingerprint in output |
| New guard added | build fingerprint in /atlas reply; RG-ATLAS-002-build-fingerprint-present.sh |

---

## Entry 3 — ATLAS-003: launchd PATH

| Field | Content |
|-------|---------|
| Symptom | /atlas today 报 spawn pnpm ENOENT |
| Root cause | launchd 环境 PATH 贫瘠 |
| Why previous process failed to catch it | No launchd-simulated regression |
| New guard added | PNPM_BIN or fixed path; env -i PATH=... probe |

---

## Entry 4 — ATLAS-004: shebang

| Field | Content |
|-------|---------|
| Symptom | PNPM_BIN 指向 pnpm 可执行文件，launchd 下仍 spawn pnpm ENOENT |
| Root cause | shebang 在 launchd 下解析失败；需 node pnpm.cjs 直接执行 |
| Why previous process failed to catch it | Shebang assumed to work |
| New guard added | NODE_BIN + PNPM_JS; spawn node pnpm.cjs |

---

## Entry 5 — PCK-ITERATION-001: 迭代记忆门禁

| Field | Content |
|-------|---------|
| Symptom | 任务在未读取 prior run evidence 的情况下修改业务逻辑 |
| Root cause | 无强制 gate 要求改前读 evidence、改后写 journal |
| Why previous process failed to catch it | No iteration-memory gate |
| New guard added | iteration-memory.sh; RG-iteration-memory-prior-journal.sh |

---

## Entry — 2026-02-21T06:55:55Z

| Field | Content |
|-------|---------|
| Symptom | sym |
| Root cause | root |
| Why previous process failed to catch it | why |
| New guard added | guard |

---


## Entry — 2026-02-21T07:23:53Z

| Field | Content |
|-------|---------|
| Symptom | System: gates were bypassable; local PASS/doc PASS but TG ran old oc-bind |
| Root cause | No single entrypoint; no pre-push enforcement; local-only identity allowed |
| Why previous process failed to catch it | Docs and manual steps were optional; no hooks |
| New guard added | Single entrypoint (pck_run.sh) + pre-push hook + identity mandatory when TARGET_SERVICE set |

---

