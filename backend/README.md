# Brewline backend (Node.js)

One Node.js project serves the café website and the owner panel today, and the `/api/v1` API in Phase 2 (see [ADR-002](../docs/adr/002-nodejs-backend.md)).

Everything runs on **sample data** (`src/data/sample.js`, Ember Coffee Co.) until the database lands.

## Run it

```bash
cd backend
npm install
npm start            # http://localhost:3000 (website) and /owner (owner panel)
npm run dev          # restarts on file changes
npm test             # domain rules + every page
```

Requires Node.js 22+.

## Environment

| Variable | Default | Use |
|---|---|---|
| `PORT` | `3000` | HTTP port |
| `BRAND_FILE` | `../brand.json`, then `../brand.example.json` | White-label brand config (ADR-009). `features.coffeePass` shows or hides Coffee Pass on the website. |

## Pages

| Path | Screen |
|---|---|
| `/` | Café website: live wait per branch, menu with sold out, Coffee Pass, beans shop, locations and hours, app links |
| `/privacy` | Privacy policy (placeholder text) |
| `/owner` | Today: sales, orders, margin vs last week, To do today, orders by hour, best sellers, Close the day |
| `/owner/menu` | Menu & prices: margins, recipe cost, Set price to suggested |
| `/owner/stock` | Stock: runs-out estimate, suggested reorder by supplier with WhatsApp |
| `/owner/staff` | Staff: shift grid with peak forecast and gaps, clock-ins, tip pool, training |
| `/owner/customers` | Customers & rewards: segments, campaign composer, program rules, results |
| `/owner/settings` | Settings (read-only for now) |

Add `?branch=2` to any owner page to switch branch.

## Layout

```
src/
  app.js            Express app (createApp is used by tests)
  server.js         starts the server
  brand.js          loads brand.json
  domain/           pure business rules: money, costing, stock, staffing
  data/sample.js    sample data, replaced by the database in Phase 2
  services/owner.js view data for each owner screen
  routes/           website and owner routes
views/              EJS templates (website/, owner/, partials/)
public/             CSS (design tokens from INSTRUCTIONS.md §4) and fonts
test/               node:test + supertest
```

## Not done yet

- Owner sign-in (email + password + 2FA). The panel is open on sample data and marked `noindex`.
- Saving anything: cash count, stock actions, campaign sending and publishing shifts show the layout only. "Set price to suggested" updates the in-memory sample.
- Online ordering on the website: it links to the app until the order API exists.
