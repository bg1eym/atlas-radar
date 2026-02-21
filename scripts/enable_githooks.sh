#!/usr/bin/env bash
set -euo pipefail
ROOT="${PCK_ROOT:-$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)}"
cd "$ROOT"
git config core.hooksPath .githooks
chmod +x .githooks/pre-push 2>/dev/null || true
echo "Hooks enabled: core.hooksPath=.githooks"
