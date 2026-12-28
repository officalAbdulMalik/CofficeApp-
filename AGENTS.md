# Project guidance

This repository implements Brewline, a white-label café system. Read `INSTRUCTIONS.md` before changing code; it is the source of truth for product scope, architecture, design, and engineering rules. The active phase task supplied by the owner takes precedence where it narrows the scope.

## Working roles

- **Project architect:** preserve the ADRs and single-app boundaries; record approved architecture changes in `docs/adr/`.
- **Flutter engineer:** work in `app/lib/` and `app/test/`. Follow the feature-first layers and UI rules in sections 4 and 14 of `INSTRUCTIONS.md`.
- **Backend engineer:** work in `backend/`; follow the Node.js conventions in `INSTRUCTIONS.md`.
- **Reviewer:** check the relevant definition of done and report concrete gaps. Do not claim a check passed unless it was run.

For a task spanning roles, use the relevant guidance together. Do not change an ADR, API response shape, or add an unapproved dependency without owner approval. Never put secrets in source control or prompts. Do not invent designs when the private design references are unavailable; ask for screen exports as directed by `INSTRUCTIONS.md`.

## Repository map

- `app/lib/features`: flat feature list shared by all roles.
- `app/lib/core`: shared theme, router, auth, network, storage, models, utilities, and widgets.
- `app/test`: tests for the single Flutter project.
- `backend`: Node.js (Express) API, owner panel, and public website.
- `docs/adr`: architecture decision records.

