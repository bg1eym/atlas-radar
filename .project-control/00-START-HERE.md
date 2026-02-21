# START HERE — Mandatory Preflight

All tasks MUST start here. Failing to follow is a process violation.

## Mandatory Workflow (Single Entry Point)

Run `npm run pck -- PCK-ID TARGET_SERVICE IDENTITY_URL` before any PCK work.
Example: `npm run pck -- PCK-CONTROL-LOCK-001 oc-bind http://localhost:3847/identity`
For local-only: `ALLOW_LOCAL_ONLY=1 npm run pck -- PCK-ID "" ""`
No feature work until pck passes. Pre-push hook blocks without recent lock.

## Canonical Paths

- [Environment Template](.project-control/01-environment/ENVIRONMENT-TEMPLATE-V2.md)
- [Mistake Book (canonical)](.project-control/00-mistakes/MISTAKEBOOK.md)
- [Iteration Reports](.project-control/03-runs/)
