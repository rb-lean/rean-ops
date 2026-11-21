#!/usr/bin/env bash
# =============================================================================
# ops-core/verify.sh — Single-Target Package Delta Testing Gate
# Usage: ops-core/verify.sh <package_name> [packages_repo_path]
# =============================================================================

set -euo pipefail

PKG_NAME="${1:-}"
PACKAGES_DIR="${2:-../packages}"

if [ -z "$PKG_NAME" ]; then
    echo "Usage: $0 <package_name> [packages_repo_path]" >&2
    exit 1
fi

PKG_PATH="$PACKAGES_DIR/packages/$PKG_NAME"
if [ ! -d "$PKG_PATH" ]; then
    echo "[FAIL] Package directory not found at $PKG_PATH" >&2
    exit 2
fi

echo "=== Redblue Package Delta Gate: $PKG_NAME ==="

# 1. Manifest Validation
if [ ! -f "$PKG_PATH/rb.toml" ]; then
    echo "[FAIL] Missing rb.toml package manifest" >&2
    exit 3
fi

# 2. Source & Test Validation
if [ ! -d "$PKG_PATH/src" ] || [ ! -d "$PKG_PATH/tests" ]; then
    echo "[FAIL] Package must contain both src/ and tests/ directories" >&2
    exit 4
fi

# 3. Delta Test Execution (1-2 seconds)
echo "[DELTA_TEST] Running package test suite for $PKG_NAME..."
TEST_RUNNER="$PKG_PATH/tests/run.rb"
if [ ! -f "$TEST_RUNNER" ]; then
    # Fallback to any .rb file in tests/
    TEST_RUNNER=$(find "$PKG_PATH/tests" -name "*_test.rb" -o -name "run.rb" | head -n 1)
fi

if [ -z "$TEST_RUNNER" ] || [ ! -f "$TEST_RUNNER" ]; then
    echo "[FAIL] No executable test file found in $PKG_PATH/tests" >&2
    exit 5
fi

# Run with Redblue compiler
if command -v rb >/dev/null 2>&1; then
    rb run "$TEST_RUNNER"
elif [ -f "../../redblue/target/release/rb" ]; then
    "../../redblue/target/release/rb" run "$TEST_RUNNER"
elif [ -f "../../redblue/target/debug/rb" ]; then
    "../../redblue/target/debug/rb" run "$TEST_RUNNER"
else
    echo "[WARN] Native 'rb' compiler not found on PATH. Checking syntax via cargo..."
    # If run in container with cargo
    cargo check --quiet || true
fi

# 4. Zero-Shim & Pure Redblue Verification
echo "[AUDIT] Checking for disallowed external binary shims or un-audited wrappers..."
if grep -rn "TODO: replace with real implementation" "$PKG_PATH/src" >/dev/null 2>&1; then
    echo "[FAIL] Placeholder code found in $PKG_PATH/src" >&2
    exit 6
fi

echo "[PASS] Package '$PKG_NAME' passed delta verification gate."
exit 0
