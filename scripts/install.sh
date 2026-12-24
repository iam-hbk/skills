#!/usr/bin/env bash
# Installs this repo's skills plus every third-party skill in skills-lock.json,
# for the current user. Extra arguments go to `skills add` (e.g. -a claude-code -a codex).
# Usage, from a checkout of this repo:  scripts/install.sh [-a <agent> ...]
#
# Third-party skills come from the exact commits in skills-lock.json. If a file doesn't
# match its recorded hash, nothing from that source repo is installed.
set -euo pipefail

# Pinned too, so an install never runs a CLI release nobody here has tried.
cli="skills@${SKILLS_CLI_VERSION:-1.12.2}"
self="${SKILLS_REPO:-iam-hbk/skills}"
repo="$(cd "$(dirname "$0")/.." && pwd)"
failed=0

# Skip the self-install while skills/ is empty: `skills add` exits non-zero on a repo with no skills.
if ls "$repo/skills"/*/SKILL.md >/dev/null 2>&1; then
  npx -y "$cli" add "$self" -g --skill '*' -y "$@" </dev/null
fi

# `skills install` only restores into a project, so restore into a temporary one and
# install globally from there. A source that fails is reported and the rest still install.
stage="$(mktemp -d)"
trap 'rm -rf "$stage"' EXIT
cp "$repo/skills-lock.json" "$stage/"
(cd "$stage" && npx -y "$cli" install --frozen-lockfile -a universal </dev/null) || failed=1
if ls "$stage/.agents/skills"/*/SKILL.md >/dev/null 2>&1; then
  npx -y "$cli" add "$stage/.agents/skills" -g --skill '*' -y "$@" </dev/null || failed=1
fi

node "$repo/scripts/skill-overrides.mjs" || failed=1

if [ "$failed" -ne 0 ]; then
  echo "install.sh: some skills were not installed, see the errors above" >&2
  exit 1
fi
