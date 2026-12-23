# SvelteKit Coding-Agent Guideline

This guide covers SvelteKit applications on Svelte 5 runes. Precedence follows `general.md` §2. Where `haikel-javascript-typescript.md` disagrees with this guide, the profile wins, except for its React component order and JSX rules: in `.svelte` files, §3 of this guide replaces them.

## 1. Scope and Version Discovery

Before editing, an agent **MUST** establish facts rather than rely on remembered SvelteKit behavior. Most published examples target SvelteKit 1 or 2 and Svelte 4, and several of their APIs no longer exist.

1. Read instruction files, the root and application `package.json`, the lockfile, `vite.config.*`, `svelte.config.*` when it exists, `src/env.ts` when it exists, TypeScript, Prettier and ESLint configuration, and environment examples. Never open populated secret files.
2. Determine the installed versions of `@sveltejs/kit`, `svelte`, the adapter, Vite, and the package manager from the manifests and lockfile.
3. Check an API in `node_modules/@sveltejs/kit/types/index.d.ts` or the official documentation for the installed major version before using it from memory.
4. Inspect neighboring routes, server modules, query wrappers, components, and import aliases before choosing placement.
5. Treat `.svelte-kit/` and `build/` as generated. `svelte-kit sync` rewrites `.svelte-kit/`; never edit it.

### MUST

- Make the smallest complete change and keep the installed SvelteKit major, adapter, and package manager.
- Use runes mode in application code. Leave `node_modules` components in the mode their authors chose.
- Keep server-only code where SvelteKit can enforce it (§6).

### AVOID

- Copying SvelteKit 2 examples into a SvelteKit 3 app, or Svelte 4 syntax into runes components.
- Upgrading SvelteKit, Svelte, or unrelated dependencies as part of a feature fix.

### SvelteKit 3 facts

- There is no `svelte.config.js`. Pass options such as `adapter`, `csp`, `prerender`, `serviceWorker`, and `compilerOptions` to `sveltekit({ ... })` in `vite.config.ts`.
- `$lib` is the `#lib` package import. Import TypeScript modules with a `.js` extension (`#lib/routes.js`) and components by file name (`#lib/components/site/page-band.svelte`).
- Environment variables are declared in `src/env.ts` with `defineEnvVars` from `@sveltejs/kit/env` and read from `$app/env/public` and `$app/env/private` at runtime (§7).
- `$app/environment` is `$app/env` (`browser`, `dev`, `building`, `version`). `$app/stores` is gone; use `$app/state`.
- `invalidateAll` is `refreshAll`. `goto` takes `replace` and `reset` options.

### SvelteKit 2 facts

- Options live in `svelte.config.js`; `$lib` is the alias; environment comes from `$env/static/*` (build time) and `$env/dynamic/*` (runtime).
- `$app/stores` is deprecated since 2.12; new code uses `$app/state`.
- Forms enhance with `use:enhance`; `invalidateAll` reruns every `load`.

### Client stack

Use these libraries when the task needs the capability:

| Need | Library | Rules |
| --- | --- | --- |
| Server state owned by the client | TanStack Query (`@tanstack/svelte-query`) | §8 |
| Shareable filters, tabs, and pages | A typed URL-state helper over `page.url` and `goto` | §8 |
| Forms | Form actions, with the Zod schema the server also uses | §5 |
| Runtime validation and inferred types | Zod (`zod`) | §5, §7 |
| Client state shared across components | A runes class in a `.svelte.ts` module, provided through context | §8 |
| Data tables | TanStack Table (`@tanstack/svelte-table` v9) | §8 |
| Reactive `Map`, `Set`, `URL`, media queries | `svelte/reactivity` | §8 |
| UI primitives | shadcn-svelte on Bits UI | `design-system.md` |
| Charts | LayerChart, through the shadcn-svelte chart component | `design-system.md` |

A repository that already uses another library for the same job keeps it. Do not add Svelte stores for state that runes already express.

## 2. Project Structure

- Routes live in `src/routes/` as `+page.svelte`, `+page.server.ts`, `+layout.svelte`, `+layout.server.ts`, `+server.ts`, and `+error.svelte`. A Next.js `route.ts` becomes `+server.ts`.
- Server-only modules live in `src/lib/server/`. SvelteKit refuses to bundle them into client code; rely on that instead of conventions.
- Components live in `src/lib/components/<area>/<entity-first-kebab-name>.svelte`, one component per file. Shared non-component code for those components goes in a `.ts` file beside them.
- Runes logic outside components lives in `.svelte.ts` files: query wrappers in `src/lib/queries/`, shared client state in `src/lib/state/`, other reusable logic in `src/lib/hooks/`. Name TanStack wrappers `createXQuery` and `createXMutation`.
- Registry code from shadcn-svelte lives in `src/lib/components/ui/` and is edited only as `design-system.md` allows. Formatters and linters skip it.
- Static files live in `static/`. Import images from `src/lib/assets/` to get hashed URLs.
- Folders that start with `_` are served like any other folder; SvelteKit has no private folders inside `src/routes/`. Keep finished but switched-off pages outside it, such as `src/disabled-routes/`, and move a folder into `src/routes/` to publish it.

## 3. Components and Runes

- Declare props with `let { label, size = "md", class: className, children }: Props = $props()`. Type `Props` above it. Use `$bindable()` only for values a parent must bind.
- Use `$state` for local state and `$state.raw` for large values that are replaced, never mutated, such as API results or geometry.
- Compute with `$derived` or `$derived.by`. Use `$effect` only to synchronize with something outside Svelte (DOM APIs, timers, observers, storage), and return its cleanup. Never write `$state` from an `$effect` to derive a value.
- A prop or `$state` value read once at the top of the script only captures its first value, and `svelte-check` warns `state_referenced_locally`. Wrap it in `$derived`, or read it inside a function.
- Render children and named parts with snippets (`{#snippet}`, `{@render children?.()}`). Do not use `export let`, slots, `$:`, or `createEventDispatcher` in runes code; pass callbacks as props.
- Use `$props.id()` for generated element IDs, and `bind:this` into a `$state<HTMLElement | null>(null)` for element references.
- Add element behavior with attachments (`{@attach fn}`). Keep existing actions; convert one when you change it.
- Order the script block: imports, types, props and context, element refs and local state, form state, queries and mutations, derived values, effects, then handlers. Keep markup free of logic beyond `{#if}`, `{#each}` with a key, and small expressions.
- Sort element attributes and component props alphabetically when order carries no meaning; spread props go last.

### Markup details that differ from React

- Svelte 5 trims whitespace at the start and end of an element's content, so `<span> gratis</span>` after a word renders the words joined. Write a kept edge space as `{" "}` and check text that joins words across inline elements.
- `style:` directives work only on elements. A component takes a `style` string prop instead.
- Prettier wraps long quoted attribute values onto several lines, which breaks CSS values such as gradients. Move a long literal into a `const` in the script and pass it as `{NAME}`.
- Use `{@html}` only for markup the code builds itself and escapes, such as JSON-LD with `<` replaced by `\u003c`. Mark the line with an ESLint disable comment that states why it is safe.
- Use `<svelte:head>` for each page's title, description, canonical link, and robots tags. Private pages add `<meta name="robots" content="noindex, nofollow" />`.

## 4. Routing, Loading, and Navigation

- Load data in server `load` functions (`+page.server.ts`, `+layout.server.ts`). Await by default. Return an unawaited promise and render it with `{#await}` only when a slow part should stream on purpose.
- Guard signed-in areas in `hooks.server.ts` or in the server `load` before other work. A universal `load` or a component check is not a guard.
- Read the current URL, params, data, and status from `page` in `$app/state`. Use `navigating` for pending navigation.
- Navigate with `goto(url, { replace, reset })`. Rerun loads with `refreshAll()` (SvelteKit 3) or `invalidate(dependency)` for one dependency.
- Throw `redirect(303, path)` and `error(404, message)` from `@sveltejs/kit`. Use 303 after a form post.
- Build links from typed route helpers instead of string literals scattered across components.
- Prerender only pages that are the same for everyone, such as an offline page or a manifest. During prerendering, reading `event.url.search` throws, so hooks read it only inside the branch that needs it. Set `prerender: { crawl: false }` when a prerendered page links to signed-in pages that would redirect.

## 5. Forms and Mutations

- A form posts to a form action in the route's `+page.server.ts` (`export const actions = { default: ... }` or named actions). The action validates with the same Zod schema the browser uses and returns `fail(400, { errors, values })` so the page can show field errors and keep the input.
- Enhance forms progressively. In SvelteKit 3, write `{@attach (form) => enhance(form, submit).destroy}` with `enhance` and `SubmitFunction` from `$app/forms`; in SvelteKit 2, `use:enhance={submit}`. The callback sets a pending flag and calls `update()` or `applyAction()`.
- Wire `aria-invalid` and `aria-describedby` on each field from the returned errors, and move focus to the first invalid field.
- Use a `+server.ts` endpoint when browser code must call the server imperatively, such as a cache purge after a mutation. Return `Response.json(...)` or `new Response(...)`.
- SvelteKit refuses form posts whose `Origin` differs from the server's own origin. Behind a proxy the server must know its public origin (§12); never turn the check off to make a deploy work.

## 6. Server Boundaries, Hooks, and the API Proxy

- `hooks.server.ts` builds per-request clients, such as a Supabase server client, into `event.locals`, guards routes, and sets security and private-cache headers. Declare the `locals` shape in `src/app.d.ts`.
- Server helpers read the current request with `getRequestEvent()` from `$app/server` instead of taking the event as an argument. They work only inside `load`, actions, endpoints, and hooks.
- Access tokens and secret keys stay on the server. Browser code calls a backend through a same-origin endpoint (`src/routes/api/backend/[...path]/+server.ts`) that attaches the token from the session.
- A proxy endpoint forwards the method, body, query string, and a request ID; drops hop-by-hop and cookie headers in both directions; and streams the upstream body back. `fetch` decompresses the upstream response, so when the upstream sends `content-encoding`, drop both `content-encoding` and `content-length`: the old length truncates the decoded body.
- Rate limits behind a proxy key on the user ID, or on `event.getClientAddress()` only after `ADDRESS_HEADER` and `XFF_DEPTH` are set (§12).

## 7. Environment Variables

- SvelteKit 3 declares every variable once in `src/env.ts`: `export const variables = defineEnvVars({ NAME: { description, public, schema } })`, with a Zod schema that trims, parses flags, and validates URLs. Read public values from `$app/env/public` and private ones from `$app/env/private`.
- Values are read when the server starts, so one image serves every environment and changing a value needs a restart, not a rebuild. Do not pass public values as Docker build arguments.
- Public names start with `PUBLIC_`. Anything without the prefix never reaches the browser; never import `$app/env/private` or `$env/*/private` from code that can run in the browser.
- SvelteKit 2 uses `$env/dynamic/*` for runtime values and `$env/static/*` only for values that may be baked into the build.
- Wrap reads in small helpers, such as `turnstileSiteKey()` or `isTextModeEnabled()`, so components do not repeat parsing or defaults.

## 8. Client State and Data

- TanStack Query owns server state in the browser. Create the `QueryClient` in the root layout, run queries in the browser only, and call `createQuery(() => ({ ... }))` and `createMutation(() => ({ ... }))` during component initialization. Wrappers take getter functions, such as `createPageQuery(() => slug, () => page)`, so the query follows reactive arguments.
- Read results directly (`query.data`, `query.isPending`, `mutation.isPending`); do not copy them into `$state`.
- Shareable filters, tabs, and page numbers live in the URL through one typed helper that parses each parameter with a fallback and writes with `goto(url, { replace: true, reset: false })`, which keeps scroll and focus.
- Use `SvelteMap`, `SvelteSet`, `SvelteURL`, and `MediaQuery` from `svelte/reactivity` when the value is rendered or tracked. A plain `Map`, `Set`, or `URL` that is local bookkeeping and never rendered stays plain, with an ESLint disable comment for `svelte/prefer-svelte-reactivity` that says why.
- Honor `prefers-reduced-motion` with `MediaQuery` or CSS, and use `svelte/transition` or CSS for motion.
- Build data tables with `@tanstack/svelte-table` v9 and `createTable`. A repository on v8 or on `@tanstack/table-core` with its own adapter keeps it until the owner asks to migrate.
  - Declare `features` with `tableFeatures({ ... })`, listing only the features the table uses (`rowSortingFeature`, `rowPaginationFeature`, `columnFilteringFeature`). Their state and APIs do not exist otherwise.
  - Keep `features`, `columns`, and the empty-rows fallback at module scope or outside reactive work. A new `[]` on every read invalidates the row models.
  - Pass changing values through getters (`get data()`, `get rowCount()`, and each slice in `state`); a value passed once does not follow later changes.
  - Set `getRowId` to the row's stable identifier.
  - For server-driven data, set `manualPagination`, `manualSorting`, and `manualFiltering`, pass `rowCount` from the response, and keep `pagination`, `sorting`, and `columnFilters` in URL state. Write changes back in `onPaginationChange`, `onSortingChange`, and `onColumnFiltersChange` with `functionalUpdate(updater, current)`; the URL change refetches through TanStack Query.
  - Render with `FlexRender`, and keep the `<table>`, `<caption>`, `<th scope>`, and empty, loading, and error states in the markup.

```svelte
<script lang="ts">
  import {
    createColumnHelper,
    createTable,
    FlexRender,
    functionalUpdate,
    rowSortingFeature,
    tableFeatures,
  } from "@tanstack/svelte-table";
  import type { SortingState } from "@tanstack/svelte-table";

  import type { Order } from "#lib/schemas/order.js";

  type Props = {
    onSortingChange: (sorting: SortingState) => void;
    orders: Order[] | undefined;
    sorting: SortingState;
  };

  let { onSortingChange, orders, sorting }: Props = $props();

  const features = tableFeatures({ rowSortingFeature });
  const columnHelper = createColumnHelper<typeof features, Order>();
  const columns = columnHelper.columns([
    columnHelper.accessor("id", { header: "Order" }),
    columnHelper.accessor("total", { header: "Total" }),
  ]);
  const emptyOrders: Order[] = [];

  const table = createTable({
    columns,
    get data() {
      return orders ?? emptyOrders;
    },
    features,
    getRowId: (order) => order.id,
    manualSorting: true,
    onSortingChange: (updater) =>
      onSortingChange(functionalUpdate(updater, sorting)),
    state: {
      get sorting() {
        return sorting;
      },
    },
  });
</script>

<table>
  <caption>Orders</caption>
  <thead>
    {#each table.getHeaderGroups() as headerGroup (headerGroup.id)}
      <tr>
        {#each headerGroup.headers as header (header.id)}
          <th scope="col">
            {#if !header.isPlaceholder}<FlexRender {header} />{/if}
          </th>
        {/each}
      </tr>
    {/each}
  </thead>
  <tbody>
    {#each table.getRowModel().rows as row (row.id)}
      <tr>
        {#each row.getAllCells() as cell (cell.id)}
          <td><FlexRender {cell} /></td>
        {/each}
      </tr>
    {/each}
  </tbody>
</table>
```

### Shared client state

Svelte runes replace Zustand and Svelte stores. Put shared state in a class with `$state` and `$derived` fields in `src/lib/state/<name>.svelte.ts`, with its actions as methods.

The server evaluates a module once per process, so `$state` at module scope is shared by every request it renders: one user's cart appears in the next user's page.

- State that holds user, tenant, or server-provided data MUST be created per request: construct it in the root or nearest layout and provide it with `createContext` from `svelte` (`setContext` and `getContext` before Svelte 5.40). Read it with the getter in components below that layout.
- Module-level `$state` is only for browser-only UI state that server rendering never writes, such as a sidebar toggle.
- The root layout survives client-side navigation, so clear user state on logout and tenant changes, or reload the page.
- Seed state from `load` data inside `untrack`, so the layout reads it once on purpose without a `state_referenced_locally` warning.
- Keep server data in TanStack Query or `load` data, not copied into shared state.

```ts
// src/lib/state/cart.svelte.ts
import { createContext } from "svelte";

export class Cart {
  itemIds = $state<string[]>([]);
  count = $derived(this.itemIds.length);

  constructor(itemIds: string[]) {
    this.itemIds = itemIds;
  }

  add(itemId: string) {
    this.itemIds.push(itemId);
  }

  clear() {
    this.itemIds = [];
  }
}

export const [getCart, setCart] = createContext<Cart>();
```

```svelte
<!-- src/routes/+layout.svelte -->
<script lang="ts">
  import { untrack } from "svelte";

  import { Cart, setCart } from "#lib/state/cart.svelte.js";

  let { children, data } = $props();

  setCart(new Cart(untrack(() => data.cartItemIds)));
</script>

{@render children()}
```

## 9. Security Headers and Content Security Policy

- Configure CSP through the `csp` option with `mode: "auto"`. SvelteKit adds a nonce or hash to every script it renders, so `script-src` needs no `'unsafe-inline'`. Add `'unsafe-eval'` only in development, where Vite needs it.
- `style-src` may keep `'unsafe-inline'` when transitions and floating panels set inline styles.
- Never add an inline `<script>` without `%sveltekit.nonce%`. JSON-LD blocks are data, not scripts, and need no nonce.
- Set the remaining headers (`X-Content-Type-Options`, `Referrer-Policy`, `Permissions-Policy`, HSTS) in `hooks.server.ts`, and `Cache-Control: private, no-store` on signed-in pages.

## 10. Service Worker and Offline Support

- Write the worker in `src/service-worker/` (or `src/service-worker.ts`) with `build`, `files`, `prerendered`, and `version` from `$service-worker`. Set `serviceWorker: { register: false }` when the layout registers it itself.
- Precache only hashed build assets, icons, and the prerendered offline page. Never cache private routes, API responses, `__data.json` route data, or signed media URLs.
- Prerender the offline page (`export const prerender = true`) and serve it when a navigation request fails.

## 11. Tooling

- Format with Prettier and `prettier-plugin-svelte` (plus `prettier-plugin-tailwindcss` when Tailwind is used), with the repository's settings. Ignore generated and vendored folders in `.prettierignore`.
- Lint with ESLint flat config: `@eslint/js`, `typescript-eslint`, `eslint-plugin-svelte` recommended and prettier configs, and `projectService` for `.svelte` and `.svelte.ts` files. Allow unused arguments that start with `_`.
- Turn off `svelte/no-navigation-without-resolve` only when the app has no `paths.base` and links come from typed route helpers. Turn off `svelte/no-useless-mustaches` when the project writes kept spaces as `{" "}` (§3).
- Type-check with `svelte-kit sync && svelte-check --tsconfig ./tsconfig.json --fail-on-warnings`. Warnings such as `state_referenced_locally` and `a11y_*` are bugs.
- Codemods such as `sv migrate` may run Prettier over the whole project. Review their diff and restore files they had no reason to touch.

## 12. Deployment with adapter-node

- Build with `vite build`; the server is `build/`. Start it with `node --env-file-if-exists=.env build` locally and plain `node build` in containers.
- Behind a reverse proxy, set `ORIGIN` to the public URL, or `PROTOCOL_HEADER=x-forwarded-proto` and `HOST_HEADER=x-forwarded-host` when the proxy (such as Traefik) sets them. Without either, form posts fail the origin check.
- Set `ADDRESS_HEADER` and `XFF_DEPTH` before trusting `getClientAddress()`.
- `BODY_SIZE_LIMIT` defaults to 512K. Raise it to the largest request the app accepts, such as one resumable upload chunk, and no higher.
- The server writes no cache to disk, so the container runs with a read-only root filesystem and no tmpfs. Follow `docker.md` for the image.

## 13. Verification

- Run the repository's format check, lint, type check, tests, and build. Fix warnings as well as errors.
- Render every changed page at a desktop and a phone width, check the browser console for errors and hydration warnings, and exercise the interactive parts: submit forms, open dialogs, switch filters.
- In Playwright, wait for `load` and then for the element under test. `networkidle` never settles while Vite's HMR socket or a third-party widget, such as Turnstile, keeps a connection open.
- Run one dev server per app; two share `.svelte-kit/` and corrupt each other's output.

## 14. Migrating from React or Next.js

Port behavior, routes, copy, classes, and accessibility unchanged; do not redesign during a migration.

| React or Next.js | SvelteKit |
| --- | --- |
| Server Component data fetching | Server `load` |
| Server Action | Form action, or a `+server.ts` endpoint for imperative calls |
| `proxy.ts` or `middleware.ts`, `next.config` headers and redirects | `hooks.server.ts` |
| `route.ts` | `+server.ts` |
| `"use cache"` and `cacheTag` | An in-memory cache with a short lifetime, purged by an endpoint after staff changes |
| `next/link`, `useRouter`, `usePathname`, `useSearchParams` | `<a href>`, `goto`, `page.url.pathname`, `page.url.searchParams` |
| `router.refresh()`, `notFound()`, `redirect()` | `refreshAll()`, `error(404)`, `redirect(303)` |
| `next/image` | `<img>` with `width`, `height`, `loading`, and `decoding` |
| `useState`, `useMemo`, `useEffect`, `useRef`, `useId` | `$state`, `$derived`, `$effect`, `bind:this`, `$props.id()` |
| React Hook Form | Form actions with the same Zod schema |
| `@tanstack/react-query`, `@tanstack/react-table` | `@tanstack/svelte-query`, `@tanstack/svelte-table` |
| Zustand store and its provider | A runes class provided through context (§8) |
| `nuqs` | The URL-state helper (§8) |
| `motion/react`, `recharts` | `svelte/transition` or CSS, LayerChart |
| shadcn/ui, Base UI `render` prop | shadcn-svelte, Bits UI `child` snippet |
| `lucide-react` | `@lucide/svelte/icons/<kebab-name>` |
| Serwist | The SvelteKit service worker (§10) |
| `NEXT_PUBLIC_*` build-time values | `PUBLIC_*` runtime values (§7) |

Keep framework-free modules (schemas, services, formatting helpers) and their tests unchanged.
