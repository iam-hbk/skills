# skills

My agent skills, kept in one place and installed into any agent that reads
`SKILL.md` (Claude Code, Codex, Cursor, Gemini CLI, OpenCode and others) with the
[`skills`](https://github.com/vercel-labs/skills) CLI.

## Layout

Each skill is a folder under `skills/`:

```
skills/<name>/
  SKILL.md        # required: frontmatter with name + description, then instructions
  scripts/ ...    # optional helper scripts, templates, references
```

`SKILL.md` frontmatter:

```yaml
---
name: my-skill            # lowercase, digits, single hyphens; must equal the folder name
description: What it does and when to use it.   # max 1024 characters
---
```

Keep skills agent-agnostic. Describe actions in plain words ("ask the user",
"run the tests") instead of one agent's tool names, and avoid hard-coded paths
such as `~/.claude/`. Agent-specific frontmatter (for example Claude Code's
`user-invocable`) is fine, other agents ignore it.

## Install

```bash
git clone git@github.com:iam-hbk/skills.git && cd skills
scripts/install.sh                         # my skills + third-party ones, prompts for agents
scripts/install.sh -a claude-code -a codex # specific agents, no agent prompt
```

`install.sh` installs my skills from this repo, then the third-party ones at the
exact versions in `skills-lock.json`, then applies `auto-skills.txt` to Claude
Code. Run it again to pick up changes. To install only my skills:
`npx skills add iam-hbk/skills -g`.

It never uninstalls. After a skill is dropped from this repo, remove it with
`npx skills remove -g <name>`.

## Which skills trigger on their own

The more skills an agent can pick from, the more often it picks the wrong one, so
only a short list triggers by itself. `auto-skills.txt` holds it:

- **auto** (`<name>`): the agent sees the name and description and may use it. At most 25.
- **helper** (`<name> helper`): the agent sees only the name. For skills that another
  skill loads, such as `better-colors` for `better-interface`.
- **manual** (not listed): hidden from the agent. Call it with `/<name>`.

`scripts/install.sh` writes this to `skillOverrides` in `~/.claude/settings.json`
(`node scripts/skill-overrides.mjs` does only that step, `--dry-run` shows it).
A skill you set to `off` yourself stays off. Three limits:

- Only Claude Code reads the setting. Other agents still see every skill.
- Some authors mark a skill manual in its own `SKILL.md` (`handoff`, `to-tickets`,
  `interface-review` and others). Listing it here doesn't make it auto.
- Plugin skills aren't covered; manage those with `/plugin`.

## Third-party skills

Skills written by other people are not copied into `skills/`. They are listed in
`skills-lock.json` with their source repo, the commit to install and a hash of
their files, and stay under their authors' licenses. Skills run with the agent's
full permissions, so nothing an author pushes reaches a machine until the lock
changes here, in a diff you can read.

These commands run from the repo root and edit the lock (they also install into
`.agents/` and `.claude/skills/` here, which git ignores):

```bash
npx skills add <owner>/<repo> --skill <name> -p     # add one
npx skills check -p                                 # what's new upstream, with diff links
npx skills update -p <name>                         # move one to its latest version
npx skills remove <name> -p                         # drop one
```

Then commit `skills-lock.json` and run `scripts/install.sh`. An entry with a `ref`
stays on that tag; the others follow their repo's default branch when you update.

The Cloudflare skills are not here because they come with Cloudflare's plugin for
Claude. For an agent without that plugin, add them from `cloudflare/skills`.

Convex skills are not here either. They belong in each Convex project, where
`npx convex ai-files install` adds them and `npx convex ai-files update` keeps
them current.

### Claude Code cloud sessions

Cloud sessions don't see your local `~/.claude/skills`. Add this to the cloud
environment's setup script:

```bash
if git clone -q https://github.com/iam-hbk/skills.git /opt/skills; then
  /opt/skills/scripts/install.sh -a claude-code || echo "skills install failed; continuing without them"
fi
```

The repo is public because a setup script only gets GitHub credentials for the
repos attached to that session; a private repo fails to clone there. The guard
keeps a failed install from blocking the session.

## Add or update skills

```bash
scripts/import-local.sh                            # import from ~/.claude/skills
scripts/import-local.sh ~/.agents/skills --force   # another source, overwrite existing
node scripts/validate.mjs                          # check every skill
```

The import never commits. It copies my skills into `skills/`, following symlinks
and dropping `.env*`, `node_modules` and OS junk. It skips the ones in
`skills-lock.json`, and for any other skill the `skills` CLI installed
(`~/.agents/.skill-lock.json`) it prints the command that adds it to the lock.
Skills copied in by hand have no lock entry, so they count as mine; remove any I
didn't write before committing.

The validator fails on a missing or mismatched `name`, a missing or over-long
`description`, anything that looks like a secret, a third-party skill with no
pinned commit, and more than 25 auto skills. It warns about content only some
agents understand.
