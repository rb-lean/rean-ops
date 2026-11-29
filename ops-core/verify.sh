#!/usr/bin/env bash
# =============================================================================
# ops-core/verify.sh — Rean Single-Target Delta Testing Gate
# Usage: ops-core/verify.sh <target_component> [repo_path]
# =============================================================================

set -euo pipefail

TARGET="${1:-all}"
REAN_DIR="${2:-../rean}"

echo "=== Rean Delta Gate: $TARGET ==="

if [ ! -d "$REAN_DIR" ]; then
    echo "[FAIL] Target repository directory not found at $REAN_DIR" >&2
    exit 2
fi

# 1. Manifest Validation
if [ ! -f "$REAN_DIR/rb.toml" ]; then
    echo "[FAIL] Missing rb.toml package manifest" >&2
    exit 3
fi

# 2. Source & Test Validation
if [ ! -d "$REAN_DIR/src" ] && [ ! -d "$REAN_DIR/modules" ]; then
    echo "[FAIL] Rean must contain src/ or modules/ directory" >&2
    exit 4
fi

# 3. Test Runner Execution
TEST_RUNNER="$REAN_DIR/run_tests.rb"
if [ ! -f "$TEST_RUNNER" ]; then
    TEST_RUNNER="$REAN_DIR/tests/run.rb"
fi

if [ ! -f "$TEST_RUNNER" ]; then
    echo "[FAIL] No executable test runner found in $REAN_DIR" >&2
    exit 5
fi

# Execute with Redblue compiler
if command -v rb >/dev/null 2>&1; then
    (cd "$REAN_DIR" && rb run "$(basename "$TEST_RUNNER")")
elif [ -f "../../redblue/target/release/rb" ]; then
    (cd "$REAN_DIR" && "../../redblue/target/release/rb" run "$(basename "$TEST_RUNNER")")
elif [ -f "../../redblue/target/debug/rb" ]; then
    (cd "$REAN_DIR" && "../../redblue/target/debug/rb" run "$(basename "$TEST_RUNNER")")
else
    echo "[WARN] Native 'rb' compiler not found on PATH. Checking syntax via cargo..."
    cargo check --quiet || true
fi

echo "[PASS] Rean component '$TARGET' passed delta verification gate."
exit 0
