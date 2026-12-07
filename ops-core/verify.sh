#!/usr/bin/env bash
# =============================================================================
# ops-core/verify.sh — Real Lean 4 + Redblue Verification Gate
# Usage: ops-core/verify.sh <component> [target_repo]
# =============================================================================

set -euo pipefail

TARGET="${1:-all}"
REAN_DIR="${2:-../target-repo}"

echo "=== Rean Delta Gate (Lean 4 + Redblue): $TARGET ==="
[ -d "$REAN_DIR" ] || { echo "[FAIL] Missing rean repo at $REAN_DIR" >&2; exit 2; }
[ -f "$REAN_DIR/rb.toml" ] || { echo "[FAIL] Missing rb.toml" >&2; exit 3; }

RB_BIN="$(command -v rb || true)"
[ -n "$RB_BIN" ] || { echo "[FAIL] 'rb' compiler binary not found on PATH" >&2; exit 4; }

export PATH="$HOME/.elan/bin:$PATH"
LEAN_BIN="$(command -v lean || true)"
[ -n "$LEAN_BIN" ] || { echo "[FAIL] Real 'lean' (Lean 4) binary not found on PATH" >&2; exit 6; }

# Reject incomplete Lean proofs
if [ -d "$REAN_DIR/lean" ] && grep -rnE '\b(sorry|admit)\b' "$REAN_DIR/lean" >/dev/null 2>&1; then
    echo "[FAIL] Unproven 'sorry' or 'admit' found in $REAN_DIR/lean/" >&2
    exit 7
fi

LEAN_RAN=0
if [ "$TARGET" != "all" ] && [ -f "$REAN_DIR/lean/${TARGET}.lean" ]; then
    echo "[LEAN 4] Type-checking lean/${TARGET}.lean..."
    (cd "$REAN_DIR" && "$LEAN_BIN" "lean/${TARGET}.lean")
    LEAN_RAN=1
else
    for lf in "$REAN_DIR/lean/"*.lean; do
        [ -f "$lf" ] || continue
        echo "[LEAN 4] Type-checking $(basename "$lf")..."
        (cd "$REAN_DIR" && "$LEAN_BIN" "lean/$(basename "$lf")")
        LEAN_RAN=$((LEAN_RAN + 1))
    done
fi
[ "$LEAN_RAN" -gt 0 ] || { echo "[FAIL] No verified .lean file found in $REAN_DIR/lean/" >&2; exit 8; }

if [ -f "$REAN_DIR/run_tests.rb" ]; then
    (cd "$REAN_DIR" && "$RB_BIN" run run_tests.rb)
elif [ -f "$REAN_DIR/tests/run.rb" ]; then
    (cd "$REAN_DIR" && "$RB_BIN" run tests/run.rb)
else
    echo "[FAIL] No test entrypoint (run_tests.rb or tests/run.rb) found." >&2
    exit 5
fi
echo "[PASS] Rean component '$TARGET' passed Lean 4 ($LEAN_RAN proof(s)) + Redblue gate."
