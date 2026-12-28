# Brewline server (Node.js)

One Node.js project with the `/api/v1` API, live updates, the café website and the owner panel, on MySQL 8 (see [ADR-002](../docs/adr/002-nodejs-backend.md)).

## Run it with Docker

```bash
cd backend
cp .env.example .env         # set DB_PASSWORD (letters and numbers)
docker compose up -d --build
docker compose exec web node src/db/setup.js --email you@cafe.com --name "Your name" --branch "Main Street"
```

`setup.js` asks for the owner password and creates the tables, a starting menu, one branch and the owner's account. For demo data instead, keep `NODE_ENV=development` and run `docker compose exec web node src/db/seed.js`.

## Run it without Docker

Needs Node.js 22+ and MySQL 8. Create the database once:

```sql
CREATE DATABASE brewline CHARACTER SET utf8mb4;
CREATE USER 'brewline'@'localhost' IDENTIFIED BY 'brewline';
GRANT ALL ON brewline.* TO 'brewline'@'localhost';
```

```bash
cd backend
npm install
npm run seed         # demo café (add "-- --reset" to wipe and start over)
npm start            # website on http://localhost:3000, panel on /owner
```

| Command | Use |
|---|---|
| `npm run dev` | Restarts on file changes |
| `npm run setup` | First install of a real café, instead of `seed` |
| `npm run migrate` | Applies new tables; `npm start` also does it |
| `npm test` | Rules, API, pages and live updates |

The tests need a second, empty database named `brewline_test`; they wipe it. Point `TEST_DATABASE_URL` elsewhere if you like.

## Settings

`npm` commands read `backend/.env` when it exists. [`.env.example`](.env.example) explains every variable: database, public address, time zone, proxy and the message provider.

The café's name, currency, tax rate and features start from `brand.json` in the repository root (or `brand.example.json`); the owner changes the name, tax and colors later under Settings.

## What is where

| Path | What |
|---|---|
| `/` | Website: live wait per branch, menu with sold-out items, cart, sign-in, pickup time, order |
| `/track/:key`, `/receipt/:key` | Live order status and receipt, by secret link |
| `/account`, `/privacy` | The customer's orders and stamps; privacy policy |
| `/owner` | Today: sales, orders, margin, things to do, close the day |
| `/owner/orders` | Every order, with refunds and status |
| `/owner/menu` | Items, prices, recipes, options, margins |
| `/owner/stock` | Ingredients, deliveries, counts, waste, suppliers |
| `/owner/staff` | Shifts, clock-ins, tips, training |
| `/owner/customers` | Segments, campaigns, rewards rules, messages from customers |
| `/owner/settings` | Brand, branches and hours, accounts, password |
| `/api/v1/…` | The API in [`INSTRUCTIONS.md`](../INSTRUCTIONS.md) §7 |
| `/api/v1/realtime` | WebSocket that says what changed; clients then fetch it |

```
migrations/       SQL files, applied in name order
src/domain/       pure rules: money, pricing, slots, costing, stock, loyalty
src/services/     everything that reads or writes the database
src/routes/       api, website and owner routes
src/db/           connection, migrations, setup, demo data
src/jobs.js       timed work: campaigns, birthday drinks, reminders
views/ public/    EJS templates, CSS, browser scripts
test/             node:test + supertest
```

## Going live

1. **Host** with Node.js 22 (or Docker) and MySQL 8, behind HTTPS. Set `PUBLIC_URL` to the public address, `NODE_ENV=production` and `TRUST_PROXY=1`.
2. **Sign-in codes**: a Twilio account for SMS or WhatsApp, in the `TWILIO_*` variables. The server refuses to start in production without it, because the development code 1234 would open every account.
3. **Your café**: `npm run setup`, then menu, branches, opening hours and staff PINs in the owner panel.
4. **Legal text**: have the privacy page (`views/website/privacy.ejs`) reviewed.
5. **Backups**: schedule `mysqldump` of the database.

Customers pay at the counter. Card payments online need a payment provider account and are not built yet (ADR-010); the panel hides Coffee Pass until they are.
