#!/usr/bin/env bash
# Purpose: `beads-export-fresh` oracle for the ship-close gate.
# Responsibilities: verify the repo invariant that `.beads/issues.jsonl` is
#   (a) git-tracked and (b) byte-identical to a fresh `bd export`; exit 1 with
#   the exact repair command otherwise.
# Rationale: issues live in the machine-local bd database, so the committed
#   JSONL export is the only thing other machines and CI can see. A stale or
#   untracked export silently loses tickets, which is exactly the failure the
#   project's tracked-export invariant exists to prevent.

set -euo pipefail

root="$(git rev-parse --show-toplevel 2>/dev/null || pwd)"
cd "$root"

export_path=".beads/issues.jsonl"

if ! command -v bd >/dev/null 2>&1; then
  echo "beads-export-fresh: 'bd' not found on PATH; cannot verify the export" >&2
  exit 1
fi

if ! git ls-files --error-unmatch "$export_path" >/dev/null 2>&1; then
  echo "beads-export-fresh: $export_path is not tracked by git" >&2
  echo "repair: bd export -o $export_path && git add -f $export_path" >&2
  exit 1
fi

tmp="$(mktemp)"
trap 'rm -f "$tmp"' EXIT

if ! bd export -o "$tmp" >/dev/null 2>&1; then
  echo "beads-export-fresh: 'bd export' failed" >&2
  exit 1
fi

if ! diff -q "$tmp" "$export_path" >/dev/null; then
  echo "beads-export-fresh: $export_path is stale relative to the bd database" >&2
  echo "repair: bd export -o $export_path && git add -f $export_path && git commit" >&2
  exit 1
fi
