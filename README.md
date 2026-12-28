# Brewline

A white-label café system in one repository.

| Part | Where | What it does |
|---|---|---|
| App | [`app/`](app) | One Flutter app. Customers order ahead and collect stamps; staff run the bar queue, the counter and the day close on a tablet. |
| Server | [`backend/`](backend) | One Node.js server on MySQL: the API with live updates, the café website with online ordering, and the owner panel. |

Everything shares one database: an order from the app, the website or the counter lands on the same bar queue, takes its ingredients from stock, adds stamps and shows in the owner's numbers.

## Try it

1. Start the server with demo data: see [`backend/README.md`](backend/README.md). The website is on `http://localhost:3000` and the owner panel on `http://localhost:3000/owner`.
2. Start the app against it: see [`app/README.md`](app/README.md).

Demo sign-ins (after `npm run seed`):

| Who | Sign in with |
|---|---|
| Owner, in the panel | `owner@ember.test`, password `ember-demo-1` |
| Manager, in the panel | `ali@ember.test`, password `ember-demo-1` (PIN 1111 approves refunds on the tablet) |
| Customer, app or website | 300 1234567, code 1234 |
| Barista, in the app | 300 0000000, PIN 1234 |

## Going live

[`backend/README.md`](backend/README.md#going-live) lists what a real café needs: a host, a message provider for sign-in codes, and store accounts.

Read [`INSTRUCTIONS.md`](INSTRUCTIONS.md) before making project changes. `CLAUDE.md` and `AGENTS.md` point to the project instructions.
