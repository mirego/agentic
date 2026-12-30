# accessibility-fixer

WCAG 2.2 Level AA accessibility audits and fixes, directly in the consumer project. Technology-agnostic: works with any UI stack through a bundled per-platform guide library.

## Skills

| Command | Description |
|---------|-------------|
| `/a11y-audit` | Accessibility audit of a platform/feature: platform detection, 4-phase workflow, report in `accessibility-audit/reports/` |
| `/a11y-fix` | Apply the fixes of an audit report: selection by severity, fixes verified one by one |
| `/a11y-review` | Accessibility review of a GitHub PR: inline comments with duplicate detection, CI mode |

### `/a11y-audit`

In-depth audit of a precise scope (one platform, one feature). Loads the bundled guides of the `a11y-guides` skill, detects the platforms present in the project, then follows the 4-phase workflow:

1. **Discovery** - inventory of custom components and quick scan of accessibility properties
2. **Deep Dive** - examination of each component (labels, traits, states, contrast, focus) against WCAG criteria
3. **Pattern Verification** - exhaustive search for every occurrence of each issue, all variants and all states
4. **Report** - report in `accessibility-audit/reports/[platform]/Accessibility_Audit_[Platform]_[Feature]_YYYY-MM-DD.md`

```
/a11y-audit
# Detected platform: iOS
# Scope: login screen
# → accessibility-audit/reports/ios/Accessibility_Audit_iOS_Login_2026-10-06.md
```

**Good practice:** audit one platform and one feature at a time. A narrow scope ("authentication flow", not "the whole app") produces actionable reports.

### `/a11y-fix`

Applies the fixes of the audit report of your choice: lists the available reports, offers selection by severity (Critical first), checks that each issue still exists before fixing it, and produces a `_FIXES_` summary with the modified files.

Strict scope: accessibility properties only - no refactoring, no logic changes.

### `/a11y-review`

Review of a PR's modified files through the `gh` CLI: inline comments posted on the offending lines, duplicate detection (skips issues already reported or already fixed), concise summary, exit codes for CI gating (0 ok / 1 critical / 2 high).

`/a11y-fix` (modifies code) and `/a11y-review` (publishes on GitHub) only start on explicit request (`disable-model-invocation`). `/a11y-audit`, which only writes its report in `accessibility-audit/`, and `a11y-guides` can be invoked automatically by the agent.

## Pipeline

```
/a11y-audit  →  audit report
     │
     ▼
/a11y-fix  →  fixes applied (Critical + High first)
     │
     ▼
/a11y-review  →  safeguard on future PRs (CI or local)
```

## Guides library

The WCAG 2.2 guides are **bundled in the package** (`a11y-guides` skill) - no clone or download is required. `npx skills add` installs the library locally (`.agents/skills/a11y-guides/references/`, or `.claude/skills/a11y-guides/references/` with Claude Code alone) and the other skills read it directly:

- **36 guides**: audit workflow, common issues, WCAG reference, per-platform guides (Web, Android, iOS, React Native, Flutter, Android TV, Fire TV, tvOS), patterns, component → WCAG mappings
- **Local resolution** through `GUIDES_MANIFEST.json` - selective loading (core + platform + conditional patterns), never the whole library
- **Versioned with the package** - the project's `skills-lock.json` pins the exact commit and hash

This library was previously distributed through the `dominiclabbe/accessibility-fixer-guides` repo (now archived - this package is the source of truth).

## Supported platforms

| Platform | Guide | Detection signals |
|----------|-------|-------------------|
| Web (HTML, React, Vue, Angular) | `GUIDE_WEB.md` | `*.jsx`, `*.tsx`, `*.html`, `*.css` |
| Android (XML, Jetpack Compose) | `GUIDE_ANDROID.md` | `*.kt`, `*.java`, `res/layout/*.xml` |
| iOS (UIKit, SwiftUI) | `GUIDE_IOS.md` | `*.swift`, `*.m`, `*.mm` |
| React Native | `GUIDE_REACT_NATIVE.md` | `*.jsx`/`*.tsx` + react-native imports |
| Flutter | `GUIDE_FLUTTER.md` | `*.dart` |
| Android TV / Fire TV | `GUIDE_ANDROID_TV.md` (+ `FIRE_OS_ADVANCED.md`) | Android + leanback/Fire OS |
| tvOS | `GUIDE_TVOS.md` | `*.swift` + tvOS |

## Prerequisites

| Command | Prerequisite |
|---------|--------------|
| `/a11y-audit` | None |
| `/a11y-fix` | None |
| `/a11y-review` | Authenticated `gh` CLI - degrades gracefully if absent |

Reports are generated in the project's language (`Langue`/`Language` section of `AGENTS.md`), otherwise in the user's language.

## Consumer project structure

```
your-project/
└── accessibility-audit/
    └── reports/             # created automatically
        ├── web/
        ├── android/
        ├── ios/
        └── pr/
```

Reports are project artifacts - commit them or not depending on the team's practice.

## Migrating from the global installation

If you were using the standalone version (commands installed in `~/.claude/commands/`):

1. Remove the old global commands: `~/.claude/commands/audit.md`, `pr-review.md`, `fix-accessibility.md`
2. Install the package with the `skills` CLI (see below)
3. Existing reports in `accessibility-audit/reports/` remain compatible - `/a11y-fix` consumes them as-is

If you were using a version distributed through APM (≤ v1.4), first remove APM and the old generated commands (`.claude/commands/`, `.opencode/commands/`, `.github/prompts/`): see the [migration in the onboarding guide](../docs/onboarding.md#migration-from-apm).

## Installation

With the [`skills`](https://github.com/vercel-labs/skills) CLI (Node >= 22.20), at the project root:

```bash
npx skills add mirego/agentic@v2.0.0 \
  --skill a11y-audit --skill a11y-fix --skill a11y-review --skill a11y-guides \
  -a claude-code -a opencode -a github-copilot
```

The skills and the guide library are copied into `.agents/skills/` (read by OpenCode, Copilot and most harnesses) and linked in `.claude/skills/` for Claude Code; with only Claude Code selected, they are real folders in `.claude/skills/`. `/a11y-audit`, `/a11y-fix` and `/a11y-review` read the guides of the `a11y-guides` skill: install the whole bundle. Commit the generated `skills-lock.json`; see the [root README](../README.md) for restoring and updating.

## Other harnesses (Pi and other agents)

The four skills follow the Agent Skills standard and are installed in `.agents/skills/`, read directly by most recent harnesses. For another harness, add it with `-a <agent>` (list of supported agents: `npx skills add --help` and the [CLI documentation](https://github.com/vercel-labs/skills/blob/main/docs/agents.md)).

**Pi** reads `.agents/skills/`: add `-a pi` to the installation command, then `/reload` in Pi. The skills can be invoked through `/skill:a11y-audit`, `/skill:a11y-fix`, `/skill:a11y-review` and `/skill:a11y-guides`, or automatically for those that allow it. On first launch, Pi asks you to approve the project before loading the project's skills.

The bundled guide library is identical for all harnesses.
