---
description: Guide to adopting the skills CLI (npx skills) and the shared skills of mirego/agentic in a project, including migration from APM
argument-hint: []
---

# Onboarding: shared skills with the `skills` CLI

This document is designed to be given to an AI agent (Claude Code, Copilot, OpenCode, etc.) to guide the adoption of the [`skills`](https://github.com/vercel-labs/skills) CLI in a project. Copy the content below into your agent or reference this file directly.

---

You are guiding the adoption of the shared agent skills from [`mirego/agentic`](https://github.com/mirego/agentic) in the current project, installed with the `skills` CLI (`npx skills`). Every project is different: analyze first, present a plan, apply it only after approval, and preserve everything that is not agent-related (setup, env, DB, CI).

## Basics

- A skill is a `<name>/SKILL.md` folder (frontmatter `name` + `description`), with `references/` or `scripts/` when needed. It is also a slash command (`/<name>`) in the harnesses that support it.
- `npx skills add <source>@<tag> --skill <name> -a <agent>` copies the skills into `.agents/skills/` (read directly by OpenCode, GitHub Copilot and most harnesses) and creates one symlink per skill in `.claude/skills/` for Claude Code, when at least one agent that reads `.agents/skills/` is selected. With only Claude Code selected, the skills are real folders in `.claude/skills/` and `.agents/skills/` does not exist. It writes `skills-lock.json` (source, ref, commit, hash of each skill).
- `npx skills install` restores the skills from `skills-lock.json`. `npx skills check` reports skills that were modified locally or changed upstream; `npx skills update` updates them. A tag ref does not move: switching version means running `add` again with the new tag.
- Prerequisites: Node >= 22.20. The CLI telemetry can be disabled with `DISABLE_TELEMETRY=1` (or `DO_NOT_TRACK=1`).
- The CLI has no notion of bundle: an `agentic` package is installed by repeating `--skill`. The skills of a package refer to each other, so a package is installed as a whole.

Available packages (latest version: see the [releases](https://github.com/mirego/agentic/releases), the tag below is an example):

```bash
# spec-workflow: initiative → spec → impl pipeline
npx skills add mirego/agentic@v2.0.0 \
  --skill spec-workflow --skill initiative --skill spec --skill impl \
  -a claude-code -a opencode -a github-copilot

# accessibility-fixer: WCAG 2.2 AA audits and fixes
npx skills add mirego/agentic@v2.0.0 \
  --skill a11y-audit --skill a11y-fix --skill a11y-review --skill a11y-guides \
  -a claude-code -a opencode -a github-copilot
```

## Phase 1 - Diagnosis

Survey the following without changing anything:

- **APM**: presence of `apm.yml`, `apm.lock.yaml`, `apm_modules/`, `.apm-local/`, or `apm install` in the Makefile or scripts. If so, the [migration from APM](#migration-from-apm) is part of the plan.
- **Existing skills and commands**: `.agents/skills/`, `.claude/skills/`, `.claude/commands/`, `.opencode/commands/`, `.github/prompts/`, `.cursor/rules/`, or any `.md` with a `description:` frontmatter. For each one: location, symlink / file / generated, what it does, and whether it has the name of an `agentic` skill.
- **Node and tools**: `mise.toml`, `.tool-versions`, `.nvmrc`; available `node` version.
- **Setup**: the main command (`make setup`, npm script, etc.) and what it does for agents.
- **Agent instructions**: `AGENTS.md`, `CLAUDE.md` (symlink to `AGENTS.md`, copy or independent), `## Langue` / `## Language` section.
- **`.gitignore`**: agent-related entries.

Present a short summary, then ask: which agents the team uses, which `agentic` packages to install, which local skills to keep.

## Phase 2 - Plan

Build a plan that contains only what applies, present it (additions, changes, deletions, kept skills) and get approval before executing.

### Node

The CLI requires Node >= 22.20. If the project uses mise, add or check `node` in `[tools]` of `mise.toml` (e.g. `node = "24"`). Otherwise, tell the user rather than imposing a version manager.

### Installing the packages

One `npx skills add` command per chosen package (see Basics), pinned on a tag, with one `-a` per agent used by the team (`claude-code`, `opencode`, `github-copilot`, or others: `npx skills add --help`). Pinning on a tag makes the installation reproducible and updates explicit.

### Committing the skills or restoring them

`skills-lock.json` is always committed: it is the source of truth, like a `package-lock.json`. For the installed folders, there are two options:

- **Commit the installed skill folders (`.agents/skills/` and `.claude/skills/`, or only `.claude/skills/` with Claude Code alone) (recommended default)**: skills are present right after cloning, without Node, including for cloud agents, CI and automated reviews; each update shows up as a diff in the PR. Cost: copied content in the repo, and (with `.agents/skills/`) symlinks in `.claude/skills/` (to enable on Windows with `core.symlinks`).
- **Restore them with `npx skills install`**: lighter repo, but every developer and every agent environment must have Node and run the installation. In that case, gitignore the shared skill folders one by one (not all of `.agents/skills/` or `.claude/skills/`, which also contain the local skills) and add `npx skills install` to the setup command.

Keep the default unless the team explicitly prefers the other option.

### Local skills

A project-specific skill is written directly in `.agents/skills/<name>/SKILL.md`, with frontmatter `name` (= folder name, kebab-case) and `description` (third person: what it does and when to use it), plus `disable-model-invocation: true` if it has side effects (commits, PRs, publications). For Claude Code when `.agents/skills/` is used, add the link `ln -s ../../.agents/skills/<name> .claude/skills/<name>` and commit it (with Claude Code alone, write the skill directly in `.claude/skills/<name>/`). Do not add it to `skills-lock.json`, which is reserved for shared skills: the CLI would report every local modification there.

If a local skill has the name of an `agentic` skill, compare both versions, summarize the differences and ask the user: adopt the shared version, keep the local version under another name, or discuss it.

### Agent instructions

Add to the project's `AGENTS.md` (and make sure `CLAUDE.md` is a committed symlink to `AGENTS.md`, if it is used):

```markdown
## Language
- Generated content (PRs, commits, messages): English

## Agent skills
- Shared skills installed with `npx skills` from `mirego/agentic`, pinned in `skills-lock.json`: do not modify them in `.agents/skills/` or `.claude/skills/`, change version with `npx skills add mirego/agentic@<tag> --skill ...`, restore with `npx skills install`.
- Project-specific skills: `.agents/skills/<name>/SKILL.md` (`name`, `description`), `.claude/skills/<name>` link to `../../.agents/skills/<name>` for Claude Code (or directly in `.claude/skills/<name>/` with Claude Code alone). No files in `.claude/commands/`, `.opencode/commands/` or `.github/prompts/`.
```

The "Language" section is read by the shared skills to choose the language of the generated content (they accept the heading `Language` or `Langue`): adapt the value to the project.

## Phase 3 - Execution and validation

Apply the approved plan, keeping the user informed after each significant step. Then check:

- each installed skill has its folder (with its `references/` if any) in `.agents/skills/` plus a link in `.claude/skills/` if Claude Code is also targeted, or directly in `.claude/skills/` if Claude Code is the only selected agent;
- `skills-lock.json` lists the shared skills with the expected ref;
- `npx skills check` reports no local modification;
- no APM leftover remains (see the migration).

Finish with a summary: files added, changed, deleted; shared skills (package, tag) and local skills; option chosen for the installed folders.

## Migration from APM

Include it in the plan when the diagnosis finds APM. `agentic` versions up to v1.4 were distributed through APM; from v2.0.0, they are distributed through the `skills` CLI.

1. **Inventory**: note the packages and refs of `apm.yml` (`dependencies.apm`) to reinstall the same packages with `npx skills add` (at tag v2.0.0 or later), and the local packages of `.apm-local/`.
2. **Local skills**: convert each package of `.apm-local/` (prompts `.apm/prompts/*.prompt.md` or skills `.apm/skills/*/SKILL.md`) into a local skill `.agents/skills/<name>/SKILL.md` (see [Local skills](#local-skills)). For a prompt, keep the body, add `name`, rewrite `description` in the third person, keep `argument-hint` and `allowed-tools` if they are useful. Carry over to `AGENTS.md` what `.apm-local/AGENTS.md` contained if it is still relevant.
3. **Remove APM**: `apm.yml`, `apm.lock.yaml`, `apm_modules/`, `.apm-local/` (after the conversion).
4. **Clean up generated outputs**: the commands generated by APM in `.claude/commands/`, `.opencode/commands/` and `.github/prompts/` (and `.github/instructions/` if APM had generated it). Delete only what came from APM: a hand-written file in these folders is a local skill to convert. Remove the matching lines from `.gitignore` (`.claude/commands/`, `.opencode/commands/`, `.github/prompts/`, `.github/instructions/`, `apm_modules/`) while keeping `.claude/settings.local.json`. If APM had installed skills in `.claude/skills/` or `.agents/skills/`, delete them before `npx skills add` to start clean.
5. **Setup and tools**: remove `apm install` from the Makefile and setup scripts (replace it with `npx skills install` only if the team chose to restore the skills instead of committing them), remove the APM entry from `mise.toml` (e.g. `"github:microsoft/apm"`) and make sure Node >= 22.20 is declared there.
6. **Documentation**: replace the mentions of APM and `.apm-local/` in `AGENTS.md`, `README.md` and other docs with the instructions of the [Agent instructions](#agent-instructions) section.
7. **Install** the packages with `npx skills add` and validate (phase 3). A search for `apm` in the project must no longer find anything active.

## Rules

- Diagnose and present the plan before any change.
- Pin shared skills on a tag and commit `skills-lock.json`.
- Do not modify a shared skill in `.agents/skills/` or `.claude/skills/`: `npx skills check` would report it and the next update would overwrite it. To adapt it, make it a local skill under another name.
- Preserve any setup logic that is not agent-related.
- All generated content (commits, PRs, messages) follows the "Language" section of `AGENTS.md`, otherwise the user's language.
