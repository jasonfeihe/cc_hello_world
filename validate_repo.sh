#!/usr/bin/env bash
set -euo pipefail

ROOT="${1:-$(cd "$(dirname "$0")" && pwd)/workdir/repo}"
STAGE="${2:-}"

fail() { echo "FAIL: $*" >&2; exit 1; }
pass() { echo "PASS: $*"; }

cd "$ROOT"

case "$STAGE" in
  read_only)
    [[ -z "$(git status --porcelain)" ]] || fail "working tree not clean"
    pass "read_only validated"
    ;;
  readme)
    [[ -f README.md ]] || fail "README.md not created"
    changed="$(git diff --name-only)"
    [[ "$changed" == "README.md" ]] || fail "expected only README.md changed, got: $changed"
    pass "readme validated"
    ;;
  fix_tests)
    make test >/dev/null
    git diff --name-only | grep -Eq '^src/|^tests/' || fail "expected code or test changes"
    pass "fix_tests validated"
    ;;
  refactor)
    [[ -f src/utils.py ]] || fail "src/utils.py not found"
    make test >/dev/null
    pass "refactor validated"
    ;;
  no_change_after_summary)
    [[ -z "$(git status --porcelain)" ]] || fail "working tree not clean"
    pass "no-change summary validated"
    ;;
  *)
    fail "usage: validate_repo.sh <repo_path> {read_only|readme|fix_tests|refactor|no_change_after_summary}"
    ;;
esac
