# AI Engineering Guidelines

These guidelines translate the project owner's engineering preferences into rules
that coding agents can execute across current and future projects. They cover
JavaScript, TypeScript, Go, frontend, backend, databases, infrastructure, financial
transactions, migrations, and deployment.

## Documents

### Project-wide

- [`general.md`](general.md) — rules every task follows: precedence, mutation
  authority, code context with Trail-Code, command output through RTK, proof,
  honest reporting, secrets, dependencies, Git, migrations, and definition of
  done.
- [`harness.md`](harness.md) — repository setup, `AGENTS.md`, README,
  documentation, ADRs, planning, CI, hooks, and runbooks. Agents read it only
  for setup or process work, and it defers to a repository's own harness.
- [`preferences.md`](preferences.md) — owner's cross-stack quality profile for
  code rhythm, complete-scope cleanup, frontend libraries, interface design,
  natural writing, verification, Git delivery, and comments.
- [`checklists/`](checklists) — short rule checklists the installer copies into
  the managed `AGENTS.md` block, so agents see the core rules without opening
  another file.
- [`templates/`](templates) — the owner's `golangci-lint` and Prettier configs,
  installed with `--configs`.
- [`ignores/README.md`](ignores/README.md) — supported coding-agent ignore files,
  shared exclusions, tool mappings, and security limitations.
- [`CHANGELOG.md`](CHANGELOG.md) — version history and notable behavior changes.
- [`RELEASING.md`](RELEASING.md) — versioning, validation, tagging, and release
  procedure.

### JavaScript and TypeScript

- [`guidelines/javascript-typescript.md`](guidelines/javascript-typescript.md) —
  language-level JavaScript and TypeScript rules.
- [`guidelines/haikel-javascript-typescript.md`](guidelines/haikel-javascript-typescript.md) —
  owner's TypeScript profile: Prettier defaults, import and declaration order,
  React/Next feature structure, React Query hooks, typed data boundaries, and
  verification.
- [`guidelines/astro.md`](guidelines/astro.md) — Astro rendering modes,
  file-based routing, content collections, islands, UI integrations, CMS and
  i18n boundaries, web quality, testing, and static deployment.
- [`guidelines/nextjs.md`](guidelines/nextjs.md) — Next.js App Router, React,
  client/server boundaries, state, forms, UI, accessibility, and deployment.
- [`guidelines/sveltekit.md`](guidelines/sveltekit.md) — SvelteKit on Svelte 5
  runes: version facts for SvelteKit 2 and 3, components, loading, form
  actions, the API proxy, runtime environment, CSP, adapter-node, and porting
  from Next.js.
- [`guidelines/nestjs.md`](guidelines/nestjs.md) — NestJS modules, dependency
  injection, HTTP contracts, authentication, persistence integration, and
  operations.

### Go

- [`guidelines/go.md`](guidelines/go.md) — language-level Go rules.
- [`guidelines/haikel-go.md`](guidelines/haikel-go.md) — owner's Go service
  profile: domain module layout, semantic spacing, handler/usecase/repository
  workflows, GORM access, finance invariants, migration safety, and verification.
- [`guidelines/echo.md`](guidelines/echo.md) — Echo routing, middleware, HTTP
  boundaries, authentication, security, and lifecycle.
- [`guidelines/fiber.md`](guidelines/fiber.md) — Fiber app construction, routing,
  middleware, request lifetime, HTTP contracts, security, testing, and graceful
  shutdown.
- [`guidelines/gorm-postgresql.md`](guidelines/gorm-postgresql.md) — GORM,
  PostgreSQL, repositories, transactions, locking, exact money, and migrations.

### Infrastructure

- [`guidelines/docker.md`](guidelines/docker.md) — reproducible images,
  multi-stage builds, BuildKit, runtime security, Compose, health checks,
  migrations, CI delivery, and Kubernetes interoperability.

### Frontend design

- [`guidelines/design-system.md`](guidelines/design-system.md) — ReUI on shadcn
  `base-nova`, Geist Sans and Geist Mono, oklch tokens, theming, flat surfaces,
  layout, components, motion, accessibility, and Svelte ports. Applies to
  from-scratch projects where the owner mentions ReUI, with the ReUI MCP
  workflow; handover projects keep their existing system.

### Learning

- [`guidelines/tutor.md`](guidelines/tutor.md) — opt-in tutor and reviewer
  mode: the agent explains while sending the complete code, the owner types it
  by hand, the agent reviews. Includes per-task switches, a LeetCode-style
  drill mode, and a progress log in `.agents/tutor-log.md` that picks your
  next drill. Install it with `--include tutor`, or add `include tutor` to
  `.ai-guideline.conf` so later runs keep it.

### AI decision systems

- [`guidelines/typesafe-ai.md`](guidelines/typesafe-ai.md) — TypeSafe System One
  and Jev question design, probabilities, policy composition, safe execution,
  and evaluation.

## Automated Installation

`install.sh` recursively detects supported stacks, including applications in a
monorepo, evaluates each workspace independently, and installs only the
applicable documents. Preview the selection before writing:

```bash
./install.sh --dry-run /path/to/project
```

Install the selected guidelines:

```bash
./install.sh /path/to/project
```

### Install directly with `curl`

From the target project's root, preview a remote installation:

```bash
curl -fsSL https://raw.githubusercontent.com/haikelz/ai-guideline/master/install.sh \
  | bash -s -- --dry-run .
```

Then install:

```bash
curl -fsSL https://raw.githubusercontent.com/haikelz/ai-guideline/master/install.sh \
  | bash -s -- .
```

To create one ignore file for the coding agent you use, add
`--ignore-agent <agent>` after `bash -s --`:

```bash
# Codex/OpenCode: creates .ignore
curl -fsSL https://raw.githubusercontent.com/haikelz/ai-guideline/master/install.sh \
  | bash -s -- --ignore-agent codex .

# Cursor: creates .cursorignore
curl -fsSL https://raw.githubusercontent.com/haikelz/ai-guideline/master/install.sh \
  | bash -s -- --ignore-agent cursor .
```

To install into another directory, replace `.` with its path. Arguments after
`bash -s --` are passed to the installer, so options can be combined:

```bash
curl -fsSL https://raw.githubusercontent.com/haikelz/ai-guideline/master/install.sh \
  | bash -s -- --force /path/to/project
```

The piped installer downloads only the detected guidelines and the ignore-file
template over HTTPS. For reproducible automation, pin both the installer and its
downloaded files to a reviewed tag or commit:

```bash
REF='<tag-or-full-commit-sha>'
curl -fsSL "https://raw.githubusercontent.com/haikelz/ai-guideline/$REF/install.sh" \
  | AI_GUIDELINE_REF="$REF" bash -s -- .
```

Review-first installation is safer than piping an uninspected moving branch:

```bash
curl -fsSLo /tmp/ai-guideline-install.sh \
  https://raw.githubusercontent.com/haikelz/ai-guideline/master/install.sh
less /tmp/ai-guideline-install.sh
bash /tmp/ai-guideline-install.sh --dry-run --ignore-agent codex .
bash /tmp/ai-guideline-install.sh --ignore-agent codex .
rm /tmp/ai-guideline-install.sh
```

The installer reports its embedded version with `./install.sh --version`. Remote
mode downloads `VERSION` and `CHECKSUMS.sha256`, verifies every selected
guideline and ignore template before writing to the target, and rejects an
installer/source version mismatch. A downloaded installer also verifies its own
checksum. A piped script cannot verify itself before execution, and checksums
from the same source provide integrity rather than source authenticity. For
automation, prefer an immutable reviewed tag and verify the downloaded script
before running it.

`AI_GUIDELINE_BASE_URL` can point the downloaded installer at another HTTPS raw
content mirror. `AI_GUIDELINE_REF` defaults to the moving `master` branch; set it
to an immutable release tag or full commit SHA for reproducible installation.

The installer writes this project-local layout. The agent ignore file appears
only when `--ignore-agent` is selected. `GEMINI.md` (containing `@./AGENTS.md`)
appears only when the project has `.gemini/` or uses `--ignore-agent gemini`;
an existing `GEMINI.md` is left alone with a warning if it does not import
`AGENTS.md`.

```text
<selected-agent-ignore-file>
AGENTS.md
GEMINI.md                     # only for Gemini projects
.agents/
├── general.md
├── preferences.md
├── harness.md
├── .ai-guideline-manifest
├── .ai-guideline-workspaces  # only with --workspace-instructions
└── guidelines/
    ├── tutor.md              # only with include tutor
    └── <detected-stack>.md
```

It also appends or refreshes a bounded block in the target's root `AGENTS.md`
that carries the rule checklists and context profiles. Content outside these
markers is preserved:

```text
<!-- AI-GUIDELINES:BEGIN -->
...
<!-- AI-GUIDELINES:END -->
```

Commit `.agents/` with the project. If Git ignores it, `AGENTS.md` links to
files that do not exist in fresh clones, CI, or worktrees; the installer prints a
warning in that case.

When the guidelines must stay out of a repository's history, such as a client or
company project, install with `--local`. The installer then lists `.agents/`,
`AGENTS.md`, `GEMINI.md`, the ignore file, and any config file it wrote in
`.git/info/exclude`, so `git status` stays clean and nothing is committed. Only
your clone sees the guidelines. A file Git already tracks, such as a team
`AGENTS.md`, cannot be hidden this way; the installer warns and leaves it
visible.

```bash
./install.sh --local /path/to/company-project
```

### Rule checklists

Agents skip guideline files they are only pointed to, so the managed block also
carries short checklists of the rules agents miss most: one for every task,
plus one per detected language from [`checklists/`](checklists). They stay in
the agent's context with `AGENTS.md`, about 700 words in total, while the full
guidelines stay a reference. The last core item has the agent re-read its diff
against the checklists and report each item before calling the work done. Each
line cites the section it summarizes, so the full guideline stays the source of
truth.

### Formatter and linter configs

Rules a tool can enforce work better as configuration than as prose. With
`--configs`, the installer adds the owner's configs from
[`templates/`](templates) where a workspace has none:

| Workspace | File | Enforces |
| --- | --- | --- |
| Go module | `.golangci.yml` | `gofmt` with simplify, `goimports` with the module as local prefix (the three import groups), `errorlint`, and `nolintlint` requiring a reason |
| JavaScript or TypeScript package | `.prettierrc.json` | 2 spaces, 80 columns, double quotes, semicolons, `trailingComma: "all"` |

An existing config is never changed: any `.golangci.*` file skips the Go
template, and any Prettier config, a `prettier` key in `package.json`, or
`biome.json` skips the Prettier one. The installer does not add ESLint import
ordering because it needs a plugin dependency in every project.

### Context profiles

The managed `AGENTS.md` block composes task-oriented context profiles from the
detected stack. Every task reads `general.md` and `preferences.md`, then loads
only the smallest matching companion set. Setup, documentation, CI, and process
work also loads `harness.md`. For example, a repository containing
a Next.js app and Docker configuration receives separate profiles for JavaScript
or TypeScript, Next.js application work, and container or delivery work. A
UI-only task does not load the Docker guideline, and a Docker-only task does not
load the Next.js guideline.

Profiles are navigational pointers, not copies of policy. Cross-cutting work uses
the union of only the affected profiles. This keeps agent context focused while
preserving one source of truth for each language, framework, persistence, or
infrastructure rule.

### Monorepo workflows

The default remains fast and centralized: run the installer once at the
repository root. It installs the union of required documents in root `.agents`,
records each workspace's final stack decision in the manifest, and adds path
scopes to the managed root `AGENTS.md` block. Composite detection is local to a
workspace, so GORM in one Go module and a PostgreSQL driver in another do not
incorrectly select the combined persistence guideline.

Explain every decision without writing:

```bash
./install.sh --explain /path/to/monorepo
```

The report maps evidence files to workspace paths and final stack profiles. It
also reports recognized workspace metadata such as `go.work`,
`pnpm-workspace.yaml`, `nx.json`, `turbo.json`, and `lerna.json`.

For the fastest focused setup, install only inside one workspace:

```bash
./install.sh --workspace apps/web /path/to/monorepo
./install.sh --workspace services/worker /path/to/monorepo
```

This writes `.agents`, `AGENTS.md`, and ignore files inside the selected
workspace and does not change the monorepo root or sibling workspaces.

Create package-scoped instructions only when closer instructions are useful:

```bash
./install.sh --workspace-instructions /path/to/monorepo
```

This option writes bounded managed blocks to detected workspace `AGENTS.md`
files. Existing content is preserved, paths point to the shared root `.agents`,
repeated runs are deterministic, and stale managed blocks are removed when a
workspace disappears from detection. Without this option, nested `AGENTS.md`
files are not modified.

### Detection overrides

Use repeated command-line overrides for one run:

```bash
./install.sh --include fiber --exclude docker /path/to/project
```

For durable repository decisions, create `.ai-guideline.conf` at the target
repository root with one non-executable directive per line:

```text
# Supported directives are include and exclude.
include nextjs
exclude docker
```

Supported names are `javascript-typescript`, `astro`, `nextjs`, `sveltekit`,
`nestjs`, `go`, `echo`, `fiber`, `gorm-postgresql`, `docker`, `typesafe-ai`,
and `design-system`, and `tutor`. Unknown names, malformed lines,
duplicate include/exclude conflicts, and framework selections without their
language dependency are rejected before files are written. An explicit Docker
exclusion is allowed when a project does not use containers.

The manifest records installed content hashes. On later runs, files that still
match their previous installed hash update automatically, and obsolete
unmodified guidelines are removed. A locally modified installed guideline is
never overwritten by default. Review the conflict, preserve the local policy if
it is intentional, or explicitly replace it with:

```bash
./install.sh --force /path/to/project
```

`--dry-run` never changes the target. The installer also rejects malformed
managed markers and refuses to install into this source repository.

### Coding-agent ignore files

Select the coding agent that will use the project; the installer creates or
updates only that agent's native ignore file. The shared block excludes secrets,
credentials, dependencies, generated output, caches, local state, logs,
temporary files, and compiled binaries. Existing project-specific content is
preserved outside these markers:

```text
# AI-GUIDELINES-IGNORE:BEGIN
...
# AI-GUIDELINES-IGNORE:END
```

For example, generate the Cursor or Codex/OpenCode ignore file:

```bash
./install.sh --ignore-agent cursor /path/to/project
./install.sh --ignore-agent codex /path/to/project
```

Supported agents are `cursor`, `codex`, `gemini`, `aider`, `continue`, `cline`,
`windsurf`, `roo`, and `junie`. Omit `--ignore-agent` when the project manages
these policies elsewhere; `--skip-ignore-files` remains available for existing
automation.

OpenCode does not support `.opencodeignore`; its supported generic file is
`.ignore`, which is also used by Codex file discovery. Unsupported names such as
`.claudeignore`, `.codexignore`, `.copilotignore`, and `.ampignore` are not
created. See the [ignore-file reference](ignores/README.md) for the complete
agent mapping and enforcement limitations. Ignore files reduce accidental
context and indexing, but they are not security sandboxes and may be bypassed by
terminal or plugin tools.

### Detection matrix

| Evidence found in one workspace | Guidelines selected |
| --- | --- |
| Every project | General |
| `package.json`, `tsconfig.json`, or `jsconfig.json` | JavaScript and TypeScript |
| Astro dependency or `astro.config.*` | JavaScript and TypeScript, Astro, Docker |
| Next.js dependency or `next.config.*` | JavaScript and TypeScript, Next.js, Docker |
| `@sveltejs/kit` dependency or `svelte.config.*` | JavaScript and TypeScript, SvelteKit, Docker |
| NestJS dependency or `nest-cli.json` | JavaScript and TypeScript, NestJS, Docker |
| `go.mod` | Go, Docker |
| Echo module in `go.mod` | Echo, in addition to Go |
| Fiber module in `go.mod` | Fiber, in addition to Go |
| GORM plus a PostgreSQL driver in the same `go.mod` | GORM and PostgreSQL, in addition to Go |
| Dockerfile or Compose file | Docker |
| `components.json` (shadcn or ReUI config) | Frontend design system (ReUI applies only when the owner mentions it) |
| `@typesafe-ai/sdk` in `package.json` | TypeSafe AI, in addition to JavaScript and TypeScript |
| `typesafe-sdk` in `pyproject.toml` or `requirements.txt` | TypeSafe AI |
| Never detected; opt in with `include tutor` | Tutor and reviewer mode |

The owner profile installs with its base language guideline:
`haikel-javascript-typescript.md` with JavaScript and TypeScript, and
`haikel-go.md` with Go. It cannot be excluded separately.

Generated output, dependencies, VCS metadata, vendor trees, caches, and an
existing `.agents` directory are excluded from detection. Detection does not
execute project code or read environment files. Paths containing spaces are
supported; paths containing control characters or Markdown backticks are
rejected when generating scoped instructions.

For direct HTTP integrations without an SDK dependency, use
`./install.sh --include typesafe-ai /path/to/project`, or from the project root:

```bash
curl -fsSL https://raw.githubusercontent.com/haikelz/ai-guideline/master/install.sh \
  | bash -s -- --include typesafe-ai .
```

In a monorepo, automatic detection scopes the profile to the workspace that
declares the SDK dependency. For a direct HTTP integration in a specific
workspace, use `--workspace PATH --include typesafe-ai`.

## Usage

Use `general.md` and `preferences.md` as the project-wide baseline, then load
only the applicable language, framework, persistence, and infrastructure
companions. These guidelines do not replace repository-local rules. The single
precedence chain lives in [`general.md` §2](general.md#2-requirement-language-and-precedence):
the request, then repository-local instructions and contracts, then tooling
configuration, then the `haikel-*` owner profile, then `preferences.md`, then
framework guides, then base language guides, then `general.md` and `harness.md`.

When an existing codebase conflicts with these guidelines, the agent must
distinguish contracts that must remain compatible from technical debt that must not
be copied into new code. Do not refactor outside the task's scope merely to make the
code uniform.

For framework work, load both the language guideline and the relevant companion.
For example, Next.js work uses the JavaScript and TypeScript guideline plus the
Next.js guideline. Astro work uses the language guideline plus the Astro
guideline. An Echo or Fiber service uses the Go guideline plus its HTTP framework
companion; add the GORM and PostgreSQL companion when that persistence stack is
present. Do not load unrelated framework documents merely because they exist.

## Measuring Agent Compliance

[`evals/`](evals/README.md) runs any coding agent on a fixed Go task in a fresh
repository with the guidelines installed, then scores the diff on behavior and
on the rules a script can check: import groups, blank-line rhythm, layering,
status constants, error wording, commented-out code, and added tests. Run it
before and after a guideline change to see whether agents follow the new
version better.

```bash
evals/run.sh claude -p --permission-mode acceptEdits
```

## Releases

The current release is recorded in [`VERSION`](VERSION). Release payload hashes
are published in [`CHECKSUMS.sha256`](CHECKSUMS.sha256), and Linux plus macOS CI
validates shell portability, repository contracts, Markdown, checksums, and the
installer suite. See the [release process](RELEASING.md) before changing a
version or publishing a tag.

## Core Principles

1. **Correct before elegant.** Understand ownership, contracts, and invariants
   before changing an implementation.
2. **Simple but explicit.** Choose the solution with the fewest layers, helpers,
   and names that still makes intent clear.
3. **Mechanically consistent, semantically readable.** Formatters and linters own
   mechanical policy; deliberate source structure and semantic spacing still
   require human review.
4. **Typed and validated boundaries.** Never trust external input.
5. **Visible business invariants.** Place policy in the domain or use case, enforce
   it in the database where possible, and prove it with tests.
6. **Intentional compatibility.** Do not accidentally change routes, schemas,
   envelopes, status codes, or public behavior.
7. **Verification is part of implementation.** A change is not complete until
   proof matched to the changed behavior has run.
8. **Never conceal failure.** Do not ignore errors, misrepresent test results, or
   add special cases merely to make a test pass.
