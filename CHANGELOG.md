# Changelog

All notable changes to this project are documented here. Releases follow
[Semantic Versioning](https://semver.org/).

## [Unreleased]

### Added

- `guidelines/sveltekit.md` covers SvelteKit on Svelte 5 runes: the API
  differences between SvelteKit 2 and 3, component and markup rules, server
  `load` and form actions, the same-origin API proxy, runtime environment
  variables, CSP with nonces, the service worker, ESLint and `svelte-check`,
  adapter-node behind a proxy, and a porting table from Next.js. The installer
  selects it as the `sveltekit` stack from an `@sveltejs/kit` dependency or a
  `svelte.config.*` file, together with JavaScript and TypeScript and Docker.
- `guidelines/sveltekit.md` §8 adds shared client state: a runes class in
  `src/lib/state/`, created per request in a layout and provided through
  `createContext`, because module-level `$state` is shared by every request
  the server renders. The JavaScript and TypeScript checklist points SvelteKit
  projects to it instead of Zustand.
- `guidelines/haikel-go.md` §3 sets up API documentation with swaggo for every
  Go HTTP service: the CLI pinned as a Go tool, general annotations above
  `main`, one generate command, a committed `docs/` checked in CI, and the
  swaggo handler for each Echo and Fiber major version, off in production by
  default. The Echo and Fiber guides and the Go checklist point to it.
- `guidelines/nextjs.md` names the client stack: TanStack Query, Zustand,
  React Hook Form with Zod, and TanStack Table. §12 adds Zustand rules (stores
  that hold user data are created per provider, `useShallow` for object
  selectors, hydration-safe `persist`), and §14 adds TanStack Table rules for
  stable columns, row IDs, and URL-driven server pagination and sorting.

### Changed

- TanStack Table guidance targets v9 in `guidelines/nextjs.md` §14 (`useTable`
  with `tableFeatures`) and `guidelines/sveltekit.md` §8
  (`@tanstack/svelte-table` and `createTable` with getters), replacing v8's
  `useReactTable` and the bare `@tanstack/table-core` setup. Repositories on v8
  keep it until the owner asks to migrate.
- swaggo annotations use one space after each tag and between fields, never
  aligned columns. The generate command in `guidelines/haikel-go.md` §3 drops
  `swag fmt`, which pads them, and the Go checklist says so.
- The JavaScript and TypeScript checklist points Svelte components to the
  SvelteKit guide's component order.
- Zustand replaces Jotai as the shared client store in the Next.js guide, the
  JavaScript and TypeScript profile, `preferences.md`, and the checklist.
  Repositories that already use another store keep it.
- `guidelines/nextjs.md` §17 sets up PWAs with Serwist in configurator mode
  instead of `@ducanh2912/next-pwa`. `serwist build` runs after `next build`,
  so builds keep Turbopack and no longer need `--webpack`. The templates keep
  the same caching policy, and add `precachePrerendered: false` and turn off
  `SerwistProvider`'s `cacheOnNavigation` and `reloadOnOnline` defaults.
  Projects on `next-pwa` move only when the owner asks. `docker.md` §8 runs
  `serwist build` in the build stage.

## [2.0.0] - 2026-12-19

The installer no longer writes every agent ignore file by default: pass
`--ignore-agent <agent>` to create the one your agent reads. This is the
incompatible change behind the major version.

### Added

- Opt-in `guidelines/tutor.md` (`--include tutor`): the agent explains while
  sending the complete code, the owner types it by hand, and the agent reviews
  with a run, ranked findings, and the fix for each one. Per-task switches
  (`tutor off`, `pair`, `challenge`, `drill`) and a LeetCode-style drill mode
  with a hint ladder and the full solution after each attempt.
- Tutor mode keeps an append-only progress log in `.agents/tutor-log.md`, picks
  drills that train the weakest pattern, and reports on `progress`.
- `guidelines/design-system.md` §3 adds the ReUI MCP server setup and a
  search, read, install, validate workflow for every UI task.
- `guidelines/nextjs.md` §17 adds `@ducanh2912/next-pwa` setup, applied only
  when the owner mentions PWA. The agent discovers private routes, API and
  static prefixes, deployment output, monorepo root, headers, packages to
  optimize, and build commands from the codebase, then fills a template with a
  fixed policy: network-only for documents, RSC, APIs, and private routes, and
  cache-first only for static assets.
- `preferences.md` §9 sets one comment policy for every stack: no comment
  unless it carries critical information the code cannot show. The JavaScript,
  TypeScript, and Go guides point to it instead of restating their own rules.
- `general.md` §4 makes agents find code with Trail-Code (`trail`, formerly
  graft). An agent installs the CLI when it is missing, builds the `graft/` map
  without touching tracked files, reads the `.trail/learnings/` on the files it
  changes, and runs `trail check` before committing (§10). §3 allows the
  install and the map build in read-only work.
- `general.md` §4 has agents run every shell command through RTK (`rtk`),
  installing it first when `rtk gain` fails. `rtk bypass` covers output that
  must stay complete, and `rtk` never goes into project files.
- The managed `AGENTS.md` block now carries rule checklists from
  `checklists/`: a core list for every task plus one for each detected
  language, about 700 words that agents see without opening another file. The
  last item has the agent re-read its diff against them and report each one,
  which `general.md` §12 now requires before work is done.
- `--configs` adds the owner's `.golangci.yml` (import groups through
  `goimports` local prefixes, `errorlint`, and `nolintlint`) and
  `.prettierrc.json` to workspaces that have no config of their own.
- `--local` lists everything the installer writes in `.git/info/exclude`, for
  repositories where the guidelines must not be committed. Files Git already
  tracks get a warning instead.
- `evals/` runs any coding agent on a fixed Go task in a fresh repository and
  scores its diff on behavior and on the rules a script can check. CI tests the
  checker against a reference solution and one break per rule.

### Changed

- `guidelines/design-system.md` §1 splits projects into from-scratch and
  handover. ReUI applies only when the owner mentions it; handover projects
  keep their existing component system, tokens, and fonts.
- `general.md` now holds only every-task rules and the single precedence chain
  (§2); setup, documentation, CI, and process guidance moved to the new
  `harness.md`, which defers to a repository's own harness workflow. Every
  guideline header points to that chain.
- Echo guidance targets v5 first, Next.js guidance targets 16, and Zod examples
  use the v4 API. Base and framework guides no longer contradict the `haikel-*`
  owner profiles.
- Docker guidance defaults to a single-host Dokploy profile, adds Bun images,
  and fixes the pnpm, Go builder, and distroless healthcheck examples.
- The agent ignore template anchors root-only build directories, covers more
  secret files, and keeps example env files visible.
- The installer warns when `.agents/` is ignored by Git.
- This repository's own Claude Code, Cursor, Gemini, and OpenCode wiring now
  calls `trail` instead of `graft`, and its hook shims no longer hard-code one
  machine's paths.

### Added

- A frontend design-system guideline for ReUI on shadcn `base-nova`, Geist Sans
  and Geist Mono, oklch tokens, flat surfaces, and Svelte ports. The installer
  selects it when a workspace has `components.json` and routes UI work to it.
- A TypeSafe AI and Jev decision-system guideline with scoped SDK detection,
  explicit inclusion for HTTP clients, and workspace-specific context profiles.
- `--ignore-agent` selects one coding-agent ignore file instead of generating
  every supported ignore-file variant by default.
- The installer creates a root `GEMINI.md` that imports `AGENTS.md` when the
  project has `.gemini/` or uses `--ignore-agent gemini`, and warns when an
  existing `GEMINI.md` does not import it.
- The `haikel-*` profiles and their base language guidelines now state that the
  profile wins on conflict.
- The Go and TypeScript owner profiles were re-derived from the newest reference
  services: handler route registration, error-to-message mapping, transaction
  helpers, list contracts, React Query hook modules, a shared request client,
  readonly props, ternary-null rendering, and `trailingComma: "all"`.
- Go presentation guidance now makes the reference services' route, input, and
  direct-delegation spacing conventions explicit.
- Shared whitespace conventions now apply those route, input, and delegation
  rules across Go and JavaScript/TypeScript work.
- A project-wide owner preference profile covering complete-scope cleanup,
  semantic code rhythm, preferred React tooling, non-generic interface design,
  natural Indonesian and English writing, verification, and Git delivery.
- Owner-specific JavaScript/TypeScript and Go engineering profiles derived from
  established frontend, backend, and service practices.
- Owner-specific semantic spacing rules for visually grouping authentication,
  validation, execution, persistence, transformation, and test phases.
- A precise Go module style covering domain file placement, import order,
  handler/usecase/repository workflows, vertical GORM chains, and transaction
  phase layout.
- A precise TypeScript frontend style covering ES5 trailing commas, import and
  declaration order, component rhythm, URL state, and feature file ownership.
- Workspace-aware monorepo detection with path-scoped context profiles.
- Explainable evidence, focused workspace installation, and validated stack
  overrides.
- Optional nested workspace instructions with preservation and stale cleanup.

## [1.1.0] - 2026-08-28

### Added

- Task-oriented context profiles composed from each detected project stack.
- Minimal companion loading instructions for single-area and cross-cutting work.

## [1.0.0] - 2026-08-28

### Added

- Project-wide engineering and repository quality-harness guidance.
- JavaScript, TypeScript, Astro, Next.js, and NestJS guidelines.
- Go, Echo, Fiber, GORM, and PostgreSQL guidelines.
- Docker build, runtime, Compose, delivery, and orchestration guidance.
- Stack-detecting local and remote installer with conflict-safe updates.
- Supported coding-agent ignore files with bounded managed blocks.
- Versioned remote payload checksums and installer/source mismatch detection.
- Linux and macOS continuous-integration validation.
- Reproducible tagged-release archive workflow.

[Unreleased]: https://github.com/haikelz/ai-guideline/compare/v2.0.0...HEAD
[2.0.0]: https://github.com/haikelz/ai-guideline/releases/tag/v2.0.0
[1.1.0]: https://github.com/haikelz/ai-guideline/compare/v1.0.0...v1.1.0
[1.0.0]: https://github.com/haikelz/ai-guideline/releases/tag/v1.0.0
