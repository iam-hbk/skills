#!/usr/bin/env bash
# Imports skills from a local agent folder into this repo.
# Usage, from the repo root:  scripts/import-local.sh [source-dir] [--force]
# source-dir defaults to ~/.claude/skills. Existing skills are skipped unless --force.
#
# Skills by other people are not copied: those already in skills-lock.json are skipped,
# and for any other one the `skills` CLI installed (recorded in ~/.agents/.skill-lock.json)
# it prints the command that adds it to skills-lock.json.
# Nothing is committed; review `git status` and commit yourself.
set -euo pipefail

src="${HOME}/.claude/skills"
force=0
for arg in "$@"; do
  case "$arg" in
    --force) force=1 ;;
    *) src="$arg" ;;
  esac
done

repo="$(cd "$(dirname "$0")/.." && pwd)"
dest="$repo/skills"
lock="${SKILLS_LOCK:-$HOME/.agents/.skill-lock.json}"
[ -d "$src" ] || { echo "no skills folder at $src" >&2; exit 1; }
mkdir -p "$dest"

locked="$(node -e 'console.log(Object.keys(require(process.argv[1]).skills).join("\n"))' "$repo/skills-lock.json")"

# "<name> <source>" for every lock entry installed from a remote repo other than this one.
third_party="$(node -e '
  const fs = require("fs");
  const [lock, self] = process.argv.slice(1);
  if (!fs.existsSync(lock)) process.exit(0);
  const { skills = {} } = JSON.parse(fs.readFileSync(lock, "utf8"));
  for (const [name, s] of Object.entries(skills)) {
    if (s.sourceType === "local" || !s.source || s.source === self) continue;
    // A pinned install keeps its pin: <sourceUrl>#<ref>, the form `npx skills add` accepts.
    console.log(name + " " + (s.ref && s.sourceUrl ? s.sourceUrl + "#" + s.ref : s.source));
  }' "$lock" "iam-hbk/skills")"

copied=0 skipped=0 linked=0
for dir in "$src"/*/; do
  name="$(basename "$dir")"
  # Only real skills: a folder with SKILL.md at its top level (skips synced/ and plugin caches).
  [ -f "$dir/SKILL.md" ] || { echo "skip   $name (no SKILL.md)"; continue; }

  if grep -qxF "$name" <<< "$locked"; then
    echo "3rd    $name (already in skills-lock.json)"
    linked=$((linked + 1)); continue
  fi

  source="$(printf '%s\n' "$third_party" | awk -v n="$name" '$1 == n { print $2 }')"
  if [ -n "$source" ]; then
    echo "3rd    $name is not in skills-lock.json yet; to add it: npx skills add $source --skill $name -p"
    linked=$((linked + 1)); continue
  fi

  if [ -e "$dest/$name" ] && [ "$force" -eq 0 ]; then
    echo "skip   $name (already in repo, use --force to overwrite)"; skipped=$((skipped + 1)); continue
  fi
  rm -rf "${dest:?}/$name"
  # -L follows symlinks so the repo holds real files, not links into your home folder.
  cp -RL "${dir%/}" "$dest/$name"
  find "$dest/$name" \( -name '.DS_Store' -o -name 'node_modules' -o -name '__pycache__' -o -name '.env*' \) \
    -prune -exec rm -rf {} +
  echo "copy   $name"
  copied=$((copied + 1))
done

echo "copied $copied, skipped $skipped, third-party $linked"
[ -f "$lock" ] || echo "note   no $lock found, so every skill was treated as yours; check skills/ for ones you didn't write"
node "$repo/scripts/validate.mjs" "$dest"
