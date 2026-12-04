#!/usr/bin/env bash
# =============================================================================
# ops-core/verify.sh — Rean Verification Gate
# Usage: ops-core/verify.sh <component> [target_repo]
# =============================================================================

set -euo pipefail

TARGET="${1:-all}"
REAN_DIR="${2:-../target-repo}"

echo "=== Rean Delta Gate: $TARGET ==="
[ -d "$REAN_DIR" ] || { echo "[FAIL] Missing rean repo at $REAN_DIR" >&2; exit 2; }
[ -f "$REAN_DIR/rb.toml" ] || { echo "[FAIL] Missing rb.toml" >&2; exit 3; }

RB_BIN="$(command -v rb || true)"
[ -n "$RB_BIN" ] || { echo "[FAIL] 'rb' compiler binary not found on PATH" >&2; exit 4; }

if [ -f "$REAN_DIR/run_tests.rb" ]; then
    (cd "$REAN_DIR" && "$RB_BIN" run run_tests.rb)
elif [ -f "$REAN_DIR/tests/run.rb" ]; then
    (cd "$REAN_DIR" && "$RB_BIN" run tests/run.rb)
else
    echo "[FAIL] No test entrypoint (run_tests.rb or tests/run.rb) found." >&2
    exit 5
fi
echo "[PASS] Rean component '$TARGET' passed verification gate."
