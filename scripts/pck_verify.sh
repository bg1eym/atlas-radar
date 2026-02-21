#!/usr/bin/env bash
set -euo pipefail
ROOT="${PCK_ROOT:-$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)}"
cd "$ROOT"
bash "$ROOT/scripts/preflight_gate.sh"
bash "$ROOT/scripts/accept_identity.sh"
