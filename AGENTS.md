# AGENTS.md

## Repository Overview

CLI tool (`obsidian-to-blog`) that crawls an Obsidian vault starting from an entrypoint note via the official Obsidian CLI (`obsidian`) and exports standalone rendered HTML pages + image assets.

- **`src/index.ts`** — CLI entry point orchestrating connection, crawling, and HTML generation.
- **`src/obsidian.ts`** — Wrapper around the Obsidian CLI (`version`, `vault`, `files`, `open`, `eval`, `dev:dom`, `backlinks`, `read`).
- **`src/crawler.ts`** — BFS link-graph crawler over rendered HTML links and raw markdown links.
- **`src/extractor.ts`** — Opens each note in preview mode, waits for plugins (e.g. Dataview), and extracts `.markdown-preview-view` HTML.
- **`src/generator.ts`** — Rewrites internal links, copies referenced attachments, embeds frontmatter/links metadata, and writes HTML files.
- **`flake.nix`** — Nix flake packaging `obsidian-to-blog` (`packages.default`, `devShells.default`) using `fetchPnpmDeps` (`fetcherVersion = 5`) and `pnpm_10`.

## Commands

```bash
pnpm install
pnpm build          # build dist/index.js with tsup
pnpm typecheck      # tsc --noEmit
pnpm lint           # oxlint src/
pnpm format:check   # prettier --check .
pnpm check          # typecheck + lint + format:check
nix build           # build the Nix derivation
```

## Conventions

- **Nix `pnpmDeps` hash**: Whenever `pnpm-lock.yaml` changes, update `pnpmDeps.hash` in `flake.nix` and verify with `nix build`.
- **Flake tracking**: Nix flakes only see git-tracked files (`git add` new files before running `nix build`).

## Git Commits

When creating a git commit where AI was used, include a `Co-Authored-By` git trailer listing the model, tools, and email. Example:

```text
Co-Authored-By: Gemini 4 Neon via T3 Code (v0.1.8) and OpenCode (v2.2.6) <noreply@google.com>
```
