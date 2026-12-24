#!/usr/bin/env node
// Applies auto-skills.txt to Claude Code: writes `skillOverrides` in the user settings
// (~/.claude/settings.json, or under $CLAUDE_CONFIG_DIR) for every skill this repo installs.
// Other settings, other skills and any skill you turned "off" yourself are left alone.
// Usage: node scripts/skill-overrides.mjs [--dry-run]
import { existsSync, readFileSync, writeFileSync } from "node:fs";
import { homedir } from "node:os";
import { dirname, join, resolve } from "node:path";
import { fileURLToPath } from "node:url";
import { ownSkills, readLock, readModes } from "./lib.mjs";

const repo = resolve(dirname(fileURLToPath(import.meta.url)), "..");
const configDir = process.env.CLAUDE_CONFIG_DIR || join(homedir(), ".claude");
const file = join(configDir, "settings.json");

if (!existsSync(configDir)) {
  console.log(`no ${configDir}, so Claude Code isn't set up here; skipped skillOverrides`);
  process.exit(0);
}

let settings = {};
if (existsSync(file)) {
  try {
    settings = JSON.parse(readFileSync(file, "utf8") || "{}");
  } catch (error) {
    console.error(`${file} is not valid JSON (${error.message}); left it unchanged`);
    process.exit(1);
  }
}

const VALUE = { helper: "name-only", manual: "user-invocable-only" };
const modes = readModes(repo);
const overrides = { ...settings.skillOverrides };
const count = { auto: 0, helper: 0, manual: 0 };

for (const name of [...ownSkills(repo), ...Object.keys(readLock(repo))].sort()) {
  const mode = modes.get(name) ?? "manual";
  count[mode]++;
  if (overrides[name] === "off") continue;
  if (mode === "auto") delete overrides[name]; // absent means on
  else overrides[name] = VALUE[mode];
}

const summary = `${count.auto} auto, ${count.helper} helpers, ${count.manual} manual only`;
if (process.argv.includes("--dry-run")) {
  console.log(JSON.stringify(overrides, null, 2));
  console.log(`would set: ${summary}`);
} else {
  writeFileSync(file, JSON.stringify({ ...settings, skillOverrides: overrides }, null, 2) + "\n");
  console.log(`${file}: ${summary}`);
}
