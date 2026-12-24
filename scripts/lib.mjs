// Readers shared by validate.mjs and skill-overrides.mjs.
import { existsSync, readFileSync, readdirSync } from "node:fs";
import { join } from "node:path";

/** Third-party skills: name -> lock entry. */
export function readLock(repo) {
  return JSON.parse(readFileSync(join(repo, "skills-lock.json"), "utf8")).skills;
}

/** Names of the skills written in this repo. */
export function ownSkills(repo) {
  const dir = join(repo, "skills");
  return existsSync(dir) ? readdirSync(dir).filter((d) => existsSync(join(dir, d, "SKILL.md"))) : [];
}

/** auto-skills.txt as name -> "auto" | "helper" (any other word is returned as written). */
export function readModes(repo) {
  const modes = new Map();
  for (const line of readFileSync(join(repo, "auto-skills.txt"), "utf8").split(/\r?\n/)) {
    const [name, mode = "auto"] = line.replace(/#.*/, "").trim().split(/\s+/);
    if (name) modes.set(name, mode);
  }
  return modes;
}
