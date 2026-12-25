#!/usr/bin/env bash
# Setup for per-workspace environments on this repo.
# This repo is a GitHub profile README with static assets — no build step.
# Verify the basics and exit.
set -euo pipefail

# Ensure git is present (env doctor requires it)
command -v git >/dev/null 2>&1 || { echo "git not found" >&2; exit 1; }

# Ensure we're inside a git repo (works for both regular checkouts and worktrees)
git rev-parse --show-toplevel >/dev/null 2>&1 || { echo "not a git repository" >&2; exit 1; }

echo "setup: ok (no build step for this repo)" >&2
exit 0
