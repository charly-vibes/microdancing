#!/usr/bin/env bash
# Purpose: Repo-local `tests-pass` oracle for pipeline gates (green, refactor,
#   fix-review, ship-close).
# Responsibilities: run the full repo CI suite from the repo root and propagate
#   its exit code; never invent a narrower suite — the wide gate is `just ci`.
# Rationale: this project has no Cargo/pytest suite, so the global project-aware
#   fallback refuses to run. `just ci` is the single documented gate (test,
#   test-a11y, test-newsletter, build) and takes ~20s, so it is cheap enough to
#   run at every oracle check.

set -euo pipefail

root="$(git rev-parse --show-toplevel 2>/dev/null || pwd)"
cd "$root"

if ! command -v just >/dev/null 2>&1; then
  echo "tests-pass: 'just' not found on PATH" >&2
  exit 1
fi

exec just ci
