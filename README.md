<div align="center">
  <img src="assets/logo.png" width="600" />
  <p><br />Shared agent skills to standardize AI-assisted work at Mirego. Distributed with the <a href="https://github.com/vercel-labs/skills"><code>skills</code> CLI</a> to Claude Code, OpenCode, GitHub Copilot and any agent that reads <code>.agents/skills/</code>.</p>
</div>

| Section                                       | Description                                        |
| --------------------------------------------- | -------------------------------------------------- |
| [🚀 Quick start](#-quick-start)               | Install a bundle in a project                      |
| [📦 Bundles](#-bundles)                       | Available bundles and their install commands       |
| [🧩 Key concepts](#-key-concepts)             | Lockfile, updates, local skills, source of truth   |
| [🔀 Migrating from APM](#-migrating-from-apm) | Moving a project off APM (agentic v1.x)            |
| [🏷️ Release](#release)                        | Publishing a version and pinning strategies        |

## 🚀 Quick start

### Prerequisites

- Node.js >= 22.20 (for example with [mise](https://mise.jdx.dev/): `node = "24"` in `mise.toml`)

### Installation

From the root of the consumer project, install a whole bundle pinned to a tag (see [Bundles](#-bundles) for the exact commands):

```bash
npx skills add mirego/agentic@v2.0.0 \
  --skill spec-workflow --skill initiative --skill spec --skill impl \
  -a claude-code -a opencode -a github-copilot
```

When at least one agent that reads `.agents/skills/` is selected (OpenCode, GitHub Copilot, universal agents), skills are copied into `.agents/skills/` and symlinked into `.claude/skills/` for Claude Code. With only Claude Code selected, they are real folders in `.claude/skills/` and there is no `.agents/skills/`. Each skill is also a slash command (`/spec`, `/a11y-audit`, etc.) in agents that support it. Commit the generated `skills-lock.json`.

To guide an AI agent through the whole adoption (diagnosis, installation, `AGENTS.md`, migration from APM), give it the [onboarding guide](docs/onboarding.md).

## 📦 Bundles

The `skills` CLI has no notion of package: a bundle is installed by repeating `--skill`. The skills of a bundle route to each other (an entry point calls the other skills, which load shared references), so **always install a bundle whole**.

### `spec-workflow` - Development pipeline

A structured pipeline from a product vision to a shipped implementation, where every step produces a versioned document reviewed through a PR.

| Command | Description |
|---------|-------------|
| `/spec-workflow` | Pipeline dashboard: status, next action, routing |
| `/initiative` | Create a product initiative (vision, personas, user stories, breakdown into specs) |
| `/spec` | Plan a change and write a reviewable spec (discussion → spec → PR) |
| `/impl` | Implement a spec, resume it or address review comments |

```
/spec-workflow  ←  entry point: dashboard + routing
       │
       ▼
/initiative "vision"  →  initiative PR  →  review/merge
                              │
                              ├── /spec (spec 1)
                              ├── /spec (spec 2)
                              └── /spec (spec 3)
                                      │
                                      └── /impl <slug>  →  impl PR (draft)
```

For technical (RFC) or small (Lightweight) changes, the pipeline can start directly at `/spec`, which also offers a **fast-track** mode that continues with `/impl` in a single combined PR. See the [package README](spec-workflow/README.md) for prerequisites, templates and full documentation.

```bash
npx skills add mirego/agentic@v2.0.0 \
  --skill spec-workflow --skill initiative --skill spec --skill impl \
  -a claude-code -a opencode -a github-copilot
```

### `accessibility-fixer` - Accessibility audits

WCAG 2.2 AA audits and fixes in the consumer project, with an embedded guide library per platform (Web, Android, iOS, React Native, Flutter, TV).

| Command | Description |
|---------|-------------|
| `/a11y-audit` | Accessibility audit of a platform or feature: 4-phase workflow, report in `accessibility-audit/reports/` |
| `/a11y-fix` | Apply the fixes of a report: selection by severity, fixes verified one by one |
| `/a11y-review` | Accessibility review of a PR: inline comments, duplicate detection, CI mode |

```
/a11y-audit  →  report  →  /a11y-fix  →  fixes  →  /a11y-review  →  PR guardrail
```

The WCAG 2.2 guides (36 documents per platform, patterns and criteria) ship in the `a11y-guides` skill, no clone or download needed. See the [package README](accessibility-fixer/README.md).

```bash
npx skills add mirego/agentic@v2.0.0 \
  --skill a11y-audit --skill a11y-fix --skill a11y-review --skill a11y-guides \
  -a claude-code -a opencode -a github-copilot
```

## 🧩 Key concepts

### Source of truth

`skills-lock.json` is the source of truth, like `package-lock.json`: for each skill it records the source, the ref (a tag, or a branch for tree URLs), the exact commit and a hash of its content. **Commit it.** We also recommend committing the installed skill folders (`.agents/skills/` and/or `.claude/skills/`, depending on the selected agents) so skills are available right after a clone, including for cloud agents and CI; the [onboarding guide](docs/onboarding.md) describes the alternative (restore them with `npx skills install`).

### Restore, check and update

| Command | Purpose |
|---------|---------|
| `npx skills install` | Restore the skills listed in `skills-lock.json` (after a clone, or in a setup script) |
| `npx skills check` | Report skills modified locally or changed upstream, without installing |
| `npx skills update` | Update skills that track a moving ref |
| `npx skills add mirego/agentic@<tag> --skill ...` | Move a bundle to another version (the lockfile entries are replaced) |

A tag never moves, so `check` and `update` do not jump to a newer release: upgrading is an explicit `add` with the new tag. Do not edit shared skills in `.agents/skills/` or `.claude/skills/`: `check` reports the change and the next update overwrites it.

### Project-local skills

Skills specific to a project are written directly in `.agents/skills/<name>/SKILL.md`, with `name` (= folder name) and `description` in the frontmatter. For Claude Code when `.agents/skills/` is used, add a symlink `ln -s ../../.agents/skills/<name> .claude/skills/<name>` and commit it (with only Claude Code, write the skill directly in `.claude/skills/<name>/`). They are not added to `skills-lock.json`, which is reserved for shared skills.

### Telemetry

The `skills` CLI sends anonymous usage telemetry. Disable it with `DISABLE_TELEMETRY=1` (or `DO_NOT_TRACK=1`), for example in your shell profile or CI environment. Note that this also skips the [skills.sh](https://skills.sh) security audit that `npx skills update` runs before reinstalling skills from public GitHub repos.

### Frontmatter conventions

Everything in this repo is a skill (`<bundle>/skills/<name>/SKILL.md`); the CLI does not handle `.prompt.md` commands. Supported fields:

```yaml
---
name: my-skill                                       # required - kebab-case, same as the folder
description: Does X from Y. Use when Z.              # required - used for automatic invocation
argument-hint: "[expected arguments]"                # optional
disable-model-invocation: true                       # optional - for skills with side effects
allowed-tools: Read, Glob, Grep, Bash, Write, Edit   # optional
---
```

The CLI skips a `SKILL.md` without `name`. Contribution conventions are in [AGENTS.md](AGENTS.md).

## 🔀 Migrating from APM

Up to v1.4, agentic was distributed with [APM](https://github.com/microsoft/apm). Starting with v2.0.0, it is distributed with the `skills` CLI, and the `accessibility-fixer` prompts became skills. In a consumer project:

1. Remove `apm.yml`, `apm.lock.yaml`, `apm_modules/` and the APM entry in `mise.toml`, and `apm install` from the Makefile or setup scripts
2. Convert `.apm-local/` packages into local skills in `.agents/skills/<name>/SKILL.md`, then remove `.apm-local/`
3. Delete the generated `.claude/commands/`, `.opencode/commands/` and `.github/prompts/` outputs and their `.gitignore` lines
4. Install the bundles with `npx skills add` and commit `skills-lock.json`

The [onboarding guide](docs/onboarding.md#migration-from-apm) details each step and can be handed to an agent.

## Release

A tag on this repo applies to **all bundles** at once: `mirego/agentic@v2.0.0` installs version 2.0.0 of every bundle, changed or not. The tag is the only version: there is no version field to bump in the repo. A change that breaks consumers (renamed or removed skill, layout, installation method) goes to the next major version.

### Publishing a new version

1. Merge the PR with the changes
2. In a release PR, date the entry of each package `CHANGELOG.md` with the new version ("No changes" for an unchanged package)
3. Check that the skills are discovered from the repo root:
   ```bash
   npx skills add ./ --list
   ```
4. Tag and push:
   ```bash
   git tag v2.0.0
   git push origin v2.0.0
   ```
5. Create the GitHub release with notes taken from the CHANGELOGs:
   ```bash
   gh release create v2.0.0 --title "v2.0.0" --notes-file notes.md
   ```

### Updating a consumer project

1. Re-run the bundle's full `npx skills add` command from this README with the new tag (`mirego/agentic@v2.1.0`): a bundle can gain skills between versions. If the CHANGELOG says a skill was removed, uninstall it with `npx skills remove <name>`
2. Review the diff of the installed skills and commit the updated `skills-lock.json` (and the installed skill folders if they are committed)

### Pinning strategies

| Strategy | Syntax | Use |
|----------|--------|-----|
| Tag | `mirego/agentic@v2.0.0` | Recommended - immutable reference |
| Full commit SHA | `mirego/agentic@<40-character SHA>` | Maximum reproducibility. A short SHA silently installs the default branch instead |
| Branch (tree URL) | `https://github.com/mirego/agentic/tree/<branch>` | Testing a branch before it is merged - moving ref |
| No ref / `@main` | `mirego/agentic` | Default branch at install time. `@main` only works because `main` is the default branch, so it is equivalent to no ref |

`@<branch>` only resolves the named branch when it is the default branch: with any other branch name, the CLI silently installs the default branch. Use the tree URL instead, and write each slash of the branch name as `%2F` (the CLI reads only the first segment after `/tree/` as the ref): `https://github.com/mirego/agentic/tree/fix%2Fmy-change` for the branch `fix/my-change`.

### Test a branch before merging

List what a branch distributes, then install it in a scratch project before merging:

```bash
npx skills add https://github.com/mirego/agentic/tree/<branch> --list   # slashes in <branch> as %2F, e.g. tree/fix%2Fmy-change
# then, in a scratch project:
npx skills add https://github.com/mirego/agentic/tree/<branch> --skill <name> -a claude-code
```

## License

Agentic is © 2026-present [Mirego](https://www.mirego.com) and may be freely distributed under the [New BSD license](http://opensource.org/licenses/BSD-3-Clause). See the [`LICENSE.md`](https://github.com/mirego/agentic/blob/main/LICENSE.md) file.

## About Mirego

[Mirego](https://www.mirego.com) is a team of passionate people who believe that work is a place where you can innovate and have fun. We're a team of [talented people](https://www.mirego.com/en/culture) who imagine and build beautiful Web and mobile applications. We come together to share ideas and [change the world](http://www.mirego.org).

We also [love open-source software](https://open.mirego.com) and we try to give back to the community as much as we can.
