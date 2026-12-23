# JavaScript and TypeScript Checklist

These rules summarize `.agents/guidelines/haikel-javascript-typescript.md`; open its
section when the line is not enough.

- **Formatter.** Use the repository's configuration. New projects use Prettier
  with 2 spaces, 80 columns, double quotes, semicolons, and
  `trailingComma: "all"`; Astro keeps Biome at 100 columns (§2).
- **Imports.** One sorted block: application alias, then third-party packages,
  then neighboring relative files. Use `import type` for type-only imports
  (§2).
- **Names.** `kebab-case` files with entity-first component names such as
  `order-form-dialog.tsx`, `PascalCase` types and components, `camelCase`
  values, and `UPPER_SNAKE_CASE` module constants. Declare components, hooks,
  services, and handlers as named `function` declarations (§2).
- **Component order.** Props and context, refs and local state, form, queries
  and mutations, effects, render guards, handlers, derived values, then
  `return`. No blank lines inside JSX (§2). Svelte components follow the
  SvelteKit guide's order (`sveltekit.md` §3).
- **Sorted keys.** Alphabetize JSX props and object keys whose order carries no
  meaning; spread props go last (§2).
- **State ownership.** TanStack Query for server state, React Hook Form with
  Zod for nontrivial forms, TanStack Table for data tables, URL state for
  shareable filters, Zustand for shared client state (in SvelteKit, a runes
  class provided through context, `sveltekit.md` §8), and no server state
  copied into a store (`.agents/preferences.md` §4).
- **Typed boundaries.** Parse external data with a schema at the boundary and
  infer types from it instead of casting (§3).
- **Verify.** Run the repository's format check, lint, type check, tests, and
  build (§8).
