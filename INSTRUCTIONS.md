# Brewline — Build Instructions

> Complete café system: customer app, staff tablet app, owner web panel and café website on one live order queue.
> Read this whole file before writing code. When anything here conflicts with a guess, this file wins.
> Tip: in Claude Code, copy this file to the repo root as `CLAUDE.md` so it loads automatically every session.

---

## 0. Design source (open each screen before building it)

The canvas is private to its owner until shared. Share it with the team before handing these links out.

| Area | Screen | Link |
|---|---|---|
| Overview | Who uses what + flows | https://claude.ai/artifact/LnGpSveCeuBkRbnkMdYR4m#artboard-Main |
| Customer | 1 Onboarding | https://claude.ai/artifact/LnGpSveCeuBkRbnkMdYR4m#artboard-app-Onboarding |
| Customer | 2 Sign in | https://claude.ai/artifact/LnGpSveCeuBkRbnkMdYR4m#artboard-app-SignIn |
| Customer | 3 Home | https://claude.ai/artifact/LnGpSveCeuBkRbnkMdYR4m#artboard-app-Home |
| Customer | 4 Menu | https://claude.ai/artifact/LnGpSveCeuBkRbnkMdYR4m#artboard-app-Menu |
| Customer | 5 Customize | https://claude.ai/artifact/LnGpSveCeuBkRbnkMdYR4m#artboard-app-Customize |
| Customer | 6 Cart & checkout | https://claude.ai/artifact/LnGpSveCeuBkRbnkMdYR4m#artboard-app-Checkout |
| Customer | 7 Order status | https://claude.ai/artifact/LnGpSveCeuBkRbnkMdYR4m#artboard-app-Tracking |
| Customer | 8 Order history | https://claude.ai/artifact/LnGpSveCeuBkRbnkMdYR4m#artboard-app-Orders |
| Customer | 9 Order receipt | https://claude.ai/artifact/LnGpSveCeuBkRbnkMdYR4m#artboard-app-OrderDetail |
| Customer | 10 Rewards & Coffee Pass | https://claude.ai/artifact/LnGpSveCeuBkRbnkMdYR4m#artboard-app-Rewards |
| Customer | 11 Account / log out | https://claude.ai/artifact/LnGpSveCeuBkRbnkMdYR4m#artboard-app-Account |
| Customer | 12 Delete account | https://claude.ai/artifact/LnGpSveCeuBkRbnkMdYR4m#artboard-app-DeleteAccount |
| Staff | Barista queue | https://claude.ai/artifact/LnGpSveCeuBkRbnkMdYR4m#artboard-staff-Queue |
| Staff | Counter POS | https://claude.ai/artifact/LnGpSveCeuBkRbnkMdYR4m#artboard-staff-POS |
| Owner | Today | https://claude.ai/artifact/LnGpSveCeuBkRbnkMdYR4m#artboard-admin-Dashboard |
| Owner | Menu & prices | https://claude.ai/artifact/LnGpSveCeuBkRbnkMdYR4m#artboard-admin-Recipes |
| Owner | Stock | https://claude.ai/artifact/LnGpSveCeuBkRbnkMdYR4m#artboard-admin-Inventory |
| Owner | Staff | https://claude.ai/artifact/LnGpSveCeuBkRbnkMdYR4m#artboard-admin-Staff |
| Owner | Customers & rewards | https://claude.ai/artifact/LnGpSveCeuBkRbnkMdYR4m#artboard-admin-Loyalty |
| Web | Café website | https://claude.ai/artifact/LnGpSveCeuBkRbnkMdYR4m#artboard-web-Website |

If a link can't be opened by your tool, ask for a PNG export of that screen. Never invent a layout.

---

## 1. MCP servers (local dev tools, no connectors)

No claude.ai connectors are used in this project. Only the MCP servers below, added directly to the coding tool. Set them up before starting. Commands are current as of Dec 2026; confirm each against its project's docs if one fails.

### Required
| Server | Why | Setup (Claude Code) |
|---|---|---|
| **Dart & Flutter MCP** (official, Dart SDK ≥ 3.9) | Analyze/fix code, run tests, hot reload, inspect widget tree, search pub.dev | `claude mcp add --transport stdio dart -- dart mcp-server` |
| **GitHub MCP** | Branches, PRs, issues, Actions status | `claude mcp add --transport http github https://api.githubcopilot.com/mcp/ -H "Authorization: Bearer $GITHUB_PAT"` |
| **Figma MCP** | Only if the design is moved to Figma | `claude mcp add --transport http figma https://mcp.figma.com/mcp` |

### Recommended
| Server | Why | Setup |
|---|---|---|
| **Sentry** | Crash and error triage for apps + API | `claude mcp add --transport http sentry https://mcp.sentry.dev/mcp` |
| **Stripe** | Payment integration docs and test-mode objects | `claude mcp add --transport http stripe https://mcp.stripe.com` |

### Rules for using MCP tools
- Run `dart analyze` / Flutter MCP analysis after every feature; zero warnings before commit.
- Use the Dart MCP pub.dev search before adding a package; prefer packages with Dart 3 null safety, recent releases and high pub points.
- Never paste secrets into prompts. Tokens live in env vars only.
- Use Stripe **test mode** only until §12 sign-off.

---

## 2. Architecture decisions (ADRs)

Each decision is final unless the owner approves a change. Record new decisions in `/docs/adr/NNN-title.md` using the same format.

**ADR-001 — One Flutter app with permission-based roles.**
One Flutter project lives in `app/` and serves customers, staff, managers, and owners. All roles share one codebase. Permissions and the router control access; do not create separate apps or role sub-folders.

**ADR-002 — Backend is Node.js (Express) + MySQL.**
Decided by the owner on 2026-12-11, replacing Laravel. One Node.js 22 project in `backend/` serves the API, the owner panel and the café website (server-rendered EJS templates). Trade-off: buyers need Node hosting instead of cheap shared PHP hosting.
Earlier choice: Laravel 11, for cheap PHP hosting.
Rejected: Supabase/Firebase as primary backend (vendor lock-in and per-buyer cloud setup make resale harder). Supabase may be offered later as an alternative adapter.

**ADR-003 — Real-time via WebSockets from the Node.js backend** (`ws` library).
The socket says what changed and clients fetch it through the API. Clients fall back to polling every 5 s when the socket is down.

**ADR-004 — Flutter state management: Riverpod 2+ (`Notifier` / `AsyncNotifier`).**
Reason: testable, no BuildContext coupling, good for async/stream data. No Bloc, no GetX, no `StateNotifier`, no `ChangeNotifier`. Full rules in §14.3.

**ADR-005 — Navigation: GoRouter** with route constants, `StatefulShellRoute.indexedStack` for the bottom tabs, and one central `redirect` for auth and onboarding. Full rules in §14.4.

**ADR-006 — Networking: one Dio client; models immutable.**
Plain Dio in each repository (retrofit only if the team agrees later). `freezed` once a model has more than ~4 fields or needs unions; otherwise hand-written. Shared API models live in `app/lib/core/models`. Full rules in §14.7–14.8.

**ADR-007 — Feature-first architecture.**
`data` (repositories, DTOs) → `domain` (immutable models, pure business rules) → `presentation` (screens, controllers, feature widgets). Layer import rules in §14.1.

**ADR-013 — Strings and responsive sizing.**
Every user-facing string lives in ARB files (gen-l10n) from day one. Sizes come from the design artboards via `flutter_screenutil`: 390×844 for the customer app, 1194×834 for the staff app. Full rules in §14.5–14.6.

**ADR-008 — Staff app is offline-first.**
Local DB with drift (SQLite). New counter orders are written locally first, then synced through an outbox queue with idempotency keys. The queue screen must keep working with no internet.

**ADR-009 — White-label by configuration, not by code edits.**
Café name, logo, colors, currency, tax rate and feature flags come from `brand.json` (loaded with `--dart-define-from-file`) and from the backend `settings` table. Rebranding must need zero Dart changes.

**ADR-010 — Payments behind an interface.**
`PaymentGateway` contract with `MockGateway` (dev), `StripeGateway`, and room for local gateways (e.g. JazzCash / Easypaisa). Business code never calls a provider SDK directly.

**ADR-011 — Auth: phone + OTP with bearer tokens issued by the Node.js backend.**
OTP provider behind an interface (`OtpSender`): `LogOtpSender` in dev (code always `1234`), SMS/WhatsApp provider in prod. Staff log in with branch PIN on a registered tablet; owners use email + password + optional 2FA on web.

**ADR-012 — Money in integer minor units** (cents/paisa) everywhere: DB, API, Dart. Format only in the UI.

---

## 3. Repository layout

```
brewline/
├─ CLAUDE.md                      ← project instructions
├─ brand.example.json
├─ docs/adr/                      ← one short record per ADR
├─ backend/                       ← Node.js API, owner panel + website
│  └─ README.md
└─ app/                            ← the only Flutter project
   ├─ lib/
   ├─ test/
   ├─ android/
   └─ ios/
```

All roles use this single Flutter project. Feature folders stay flat; access is controlled by permissions and the router. Shared Flutter code belongs under `app/lib/core/`. Do not add `apps/`, Flutter packages, or Melos.

---

## 4. Design system (`app/lib/core/theme` and `app/lib/core/widgets`)

Build this package first. Every screen uses only these tokens and widgets.

### Colors
| Token | Hex | Use |
|---|---|---|
| `bg` | #FBFAF8 | App background |
| `bgPanel` | #F6F3EF | Owner panel background |
| `surface` | #FFFFFF | Cards |
| `ink` | #1F1A17 | Text, primary button |
| `inkMuted` | #5C534D | Secondary text |
| `border` | #ECE6DF | Card borders, dividers |
| `accent` | #C8742B | Progress, highlights (fill only, never body text) |
| `accentLight` | #F2B872 | Buttons on dark backgrounds |
| `accentSoft` | #F6E7D6 | Selected chip background |
| `accentText` | #9A5418 | Links, "Change" actions |
| `success` / `successSoft` | #2F6B55 / #E6F1EC | Open, healthy, ready |
| `danger` / `dangerSoft` | #8C3B2E / #FBE9E6 | Sold out, below target, delete |
| `staffBg` / `staffCard` | #161210 / #231D1A | Staff tablet dark theme |

### Typography
- Headings: **Bricolage Grotesque** 800, letter-spacing −0.5. Sizes: 34 / 30 / 28 / 24 / 19.
- Body: **Inter** 400–700. Sizes: 17 / 16 / 15 / 14 / 13 / 12.
- Fonts are bundled in `assets/fonts/` and declared in `pubspec.yaml`. Do **not** add the `google_fonts` package. Refer to families only through `AppFonts.display` (Bricolage Grotesque) and `AppFonts.body` (Inter); use `AppTypography.numeric(size)` for prices, timers and stamp counts.

### Shape and spacing
- Radius: card 18, primary button 16, chip 12–14, pill 99.
- Spacing scale (`AppSpacing`): `xxs 2 · xs 4 · sm 8 · smd 12 · md 16 · mdl 20 · lg 24 · xl 32 · xxl 48`. Where the design shows 14 px, use `smd 12` or `md 16`. Never invent a value.
- Screen side padding 20. Touch targets ≥ 44 px.

### Shared widgets (must exist before features)
`PrimaryButton` (56 px, full width, ink), `SecondaryButton` (52 px, outlined), `BrewCard`, `OptionChipGroup` (size/milk pickers), `QtyStepper`, `StampBar`, `StatusSteps`, `SectionRow` (account list row with chevron), `BottomNav` (Home, Menu, Orders, Account), `AppBackButton`, `ConfirmSheet`, `EmptyState`, `ErrorState`, `LoadingSkeleton`.

### UX rules from the design
- **One primary button per screen**, pinned to the bottom.
- Customize shows **size and milk only**; extras are behind an optional "Add" row and are capped by the menu settings.
- Pickup defaults to **ASAP**; time slots show only after "Change".
- Full slots are visible but disabled.
- Every list has loading, empty and error states.
- Destructive actions (log out, delete account) always confirm.

---

## 5. Domain model (database)

Use integer minor units for money and UTC timestamps.

```
branches(id, name, address, timezone, is_open, bar_capacity_per_5min, app_ordering_mode[on|busy|off])
users(id, role[customer|staff|manager|owner], name, phone, email, birthday, branch_id?, deleted_at)
menu_categories(id, name, sort)
menu_items(id, category_id, name, description, price, prep_seconds, target_margin_bp, is_active, image)
branch_item_availability(branch_id, item_id, sold_out)
modifier_groups(id, item_id, name, min, max)          -- e.g. Size(1,1), Milk(1,1), Extras(0,2)
modifiers(id, group_id, name, price_delta, cost_delta, ingredient_id?, qty?)
ingredients(id, name, unit[g|ml|pc], unit_cost, supplier_id)
recipe_lines(item_id, ingredient_id, qty)              -- per base size
stock_levels(branch_id, ingredient_id, qty, par_level)
stock_movements(id, branch_id, ingredient_id, delta, reason[sale|delivery|waste|count], ref)
orders(id, code, branch_id, user_id?, channel[app|web|counter|table], status[new|making|ready|picked_up|cancelled],
       pickup_at, shelf_code, subtotal, tax, tip, total, idempotency_key, created_at)
order_items(id, order_id, item_id, qty, unit_price, unit_cost, modifiers_json)
payments(id, order_id, gateway, status, amount, reference)
stamp_ledger(id, user_id, delta, reason[order|reward_redeem|referral|birthday|promo], order_id?)
rewards(id, user_id, type, expires_at, used_at)
coffee_pass_subscriptions(id, user_id, status, period_end, gateway_ref)
shifts(id, branch_id, user_id, starts_at, ends_at)
clock_events(id, user_id, branch_id, type[in|out], at)
tips(id, branch_id, order_id, amount)
suppliers(id, name, phone, whatsapp)
purchase_orders(id, supplier_id, branch_id, status, lines_json, total)
campaigns(id, segment, channel[push|whatsapp|sms|email], message, offer, send_at, stats_json)
settings(key, value)                                   -- brand + feature flags
```

---

## 6. Core business rules (implement as tested domain services)

1. **One queue.** Orders from every channel go to the branch queue. Broadcast `OrderCreated`, `OrderStatusChanged` on `branch.{id}` and `order.{id}` channels.
2. **Pickup slots.** Slots are 5-minute windows. A slot is full when the sum of `prep_seconds × qty` of its orders ≥ `bar_capacity_per_5min`. ASAP = first non-full slot from now + current bar backlog.
3. **App ordering mode.** `on`: normal. `busy`: new app/web orders get pickup +10 min. `off`: app/web ordering is rejected with a friendly "Back soon" message; counter still works.
4. **Status flow.** `new → making → ready → picked_up`. `ready` assigns a free shelf code (e.g. B11–B20) and sends a push notification. Any status may go to `cancelled` with a reason (staff/owner only).
5. **Stock.** On `picked_up` (or `ready` for counter), write `stock_movements` from recipe × size multiplier + modifier ingredients. When any ingredient for an item would go below zero, mark the item sold out at that branch and broadcast.
6. **Costing.** `cost = Σ(recipe qty × unit_cost) + modifier cost deltas`. `margin = (price − cost) / price`. Below `target_margin` → owner "To do". Suggested price = `ceil_to_0.10(cost / (1 − target))`.
7. **Loyalty.** +1 stamp per drink on `picked_up`. 10 stamps → create a free-drink reward and deduct 10. Referral: +2 each after the friend's first paid order. Birthday reward created 7 days before birthday, expires 7 days after.
8. **Owner "To do today"** (computed hourly + on demand): low stock (runs out in < 3 h at today's pace), margin below target, shifts where forecast orders/hour > staff capacity.
9. **Delete account.** Requires explicit confirmation. Soft delete immediately, purge personal data within 30 days (scheduled job), keep orders/receipts anonymised for tax. Cancel any active Coffee Pass first.
10. **Idempotency.** Every create-order and payment call carries an `Idempotency-Key` header; duplicates return the original response.

---

## 7. API (REST, `/api/v1`, JSON, bearer tokens)

```
GET    /health
POST   /auth/otp/request          {phone}
POST   /auth/otp/verify           {phone, code} → {token, user, is_new}   (staff send their PIN as code)
POST   /auth/logout
GET    /me
PATCH  /me                        {name, birthday, favourite_branch_id, order_notifications, invite_code}
DELETE /me                        {confirm:true}
GET    /me/rewards                → stamps, rewards, invite code
GET    /me/notifications
POST   /me/notifications/read
POST   /me/support                {message, order_id}
GET    /me/subscriptions          POST to start one, DELETE /me/subscriptions/{id} to stop
GET    /branches                  → open state, hours, wait minutes, app_ordering_mode
GET    /menu?branch_id=&channel=  → currency, tax, categories, items, modifiers, sold_out
GET    /slots?branch_id=          → [{start, full}]
POST   /orders                    (Idempotency-Key) → order
GET    /orders?status=active|past&page=
GET    /orders/{id}
POST   /orders/{id}/late          moves pickup 10 minutes
POST   /payments/intent           {order_id} → gateway payload   (not built; needs a payment provider)

# staff (role: staff+)
GET    /staff/queue?branch_id=
POST   /staff/orders              (counter / table, Idempotency-Key)
POST   /staff/orders/{id}/status  {status, payment_method, reason, manager_pin}
POST   /staff/branch/mode         {branch_id, mode: on|busy|off}
POST   /staff/items/{id}/sold-out {branch_id, sold_out}
GET    /staff/members?phone=
POST   /staff/clock               {branch_id, type: in|out, pin}
GET    /staff/shifts
GET    /staff/day?branch_id=
POST   /staff/day/close           {branch_id, counted_cash, note}

WS     /realtime                  send {token, branch_id}; receives {changed: orders|menu|branches|notifications|shifts}
```

Errors use one envelope: `{ "error": { "code": "SLOT_FULL", "message": "…", "fields": {} } }`.
Version with `/v1`; never break a shipped response shape.

---

## 8. Customer experience (`lib/features/customer`) — screen specs

| # | Screen | Must do |
|---|---|---|
| 1 | Onboarding | 3 slides, Skip on every slide, shown once (persist flag) |
| 2 | Sign in | Phone → 4-digit code (auto-advance, resend timer 30 s) → name + optional birthday. "Browse as guest" allowed; guest must sign in at checkout |
| 3 | Home | Greeting, branch + wait time (tap = branch picker), "Your usual" → Order again, stamps bar → Rewards, 2 popular items |
| 4 | Menu | Search, 4 category tabs, sold-out items dimmed and not tappable, sticky "View cart" bar |
| 5 | Customize | Size + milk chips, optional extras sheet (respect max), qty stepper, "Add to cart · total" |
| 6 | Cart & checkout | Line items (swipe to remove), pickup ASAP / Change → slot grid, payment method row, totals, stamps to earn, "Pay $X" |
| 7 | Order status | Live updates (socket), 3 steps, shelf code + name on cup, "I'm running late" (+10 min, staff notified) |
| 8 | Order history | Active / Past tabs, Reorder button per order, pull to refresh, pagination |
| 9 | Order receipt | Items, branch, payment, stamps earned, Get receipt (PDF), Report a problem, Order this again |
| 10 | Rewards | Stamp card, ready rewards, Coffee Pass entry, how it works |
| 11 | Account | Profile + Edit, Rewards, Payment methods, Favourite branch, Notifications toggle, Help, Privacy & terms, Log out (confirm sheet), Delete account link |
| 12 | Delete account | What will be lost, checkbox, red button disabled until checked, Keep my account |

Also required (not drawn yet; follow the same style): branch picker sheet, edit profile, payment methods list + add card, notification inbox, network-error and maintenance screens.

Push notifications: order ready, order delayed, reward unlocked, campaign. Deep links open the relevant screen.

---

## 9. Staff experience (`lib/features/staff`)

- **Tablet landscape only.** Dark theme.
- **Queue:** 3 columns New / Making / Ready. Each ticket shows name, channel, time waiting, drink lines in a fixed build order (size · milk · shots · extras) and one big action button.
- Waiting time turns amber after 4 min and red after 7 min.
- **App orders switch:** On / Busy / Off with a one-line explanation under it.
- **Sold out bar:** chips of sold-out items + "Mark item sold out" picker.
- **Counter POS:** category rail, item grid, cart, loyalty lookup by phone, tip 0/5/10/15 %, Card / Cash / QR pay, print receipt (ESC/POS over Bluetooth or network).
- **Clock in/out** with staff PIN; manager PIN for refunds/voids.
- **Offline:** banner when offline; orders and status changes queue in the outbox and sync in order when back online. Never lose an order.
- Optional: kitchen chime on new order; keep screen awake.

---

## 10. Owner panel and website (`backend`)

**Owner panel** (Express + EJS templates, plain CSS with the §4 tokens, responsive, works at phone width):
- Sidebar: Today, Menu & prices, Stock, Staff, Customers & rewards, Settings. Branch selector at the top.
- **Today:** 3 numbers (sales, orders, profit margin vs same weekday last week), "To do today" list with one button each, orders-by-hour chart, best sellers with profit per cup. "Close the day" produces the day report + cash count.
- **Menu & prices:** item list with margin badges, recipe editor (ingredient rows with live cost), modifier groups and limits, prep time, availability per channel, "Set price to suggested" action.
- **Stock:** table with on hand, uses/day, runs-out estimate, status; suggested reorder grouped by supplier with "Send order on WhatsApp"; receive delivery; stock count; waste log.
- **Staff:** weekly shift grid with forecast load per day, gap warnings, publish to staff app; clock-ins today; tip pool split by hours; training checklist.
- **Customers & rewards:** segments (Regulars, Slipping away 21+ days, New this month, Birthdays, Coffee Pass), campaign composer (push / WhatsApp / SMS / email, offer, expiry, send time), program rules, recent campaign results.
- Settings: brand (name, logo, colors), branches, tax, payment gateways, OTP provider, staff accounts and roles.

**Website** (Express + EJS, SEO-friendly, server-rendered): live wait per branch, menu with sold-out sync and online ordering (same API rules), Coffee Pass sign-up, beans shop with subscription, locations/hours, app download links.

Roles: owner (all branches), manager (own branch, no settings/finance export), staff (staff shell only).

---

## 11. Build order — stop and demo after each phase

1. **Foundation:** one Flutter project in `app/`, shared design system under `app/lib/core`, role permissions and router, core API client, and brand config.
2. **Backend core:** migrations, seeders (Ember Coffee Co., branches Saddar + University Road, menu from the design, 4 staff, customer "Sara" with 7 stamps), auth, menu, slots, orders, WebSocket events, feature tests.
3. **Customer app:** screens 1–12 on the real API.
4. **Staff app:** queue + switch + sold out, then POS, then offline outbox.
5. **Owner panel:** Today → Menu & prices → Stock → Staff → Customers & rewards → Settings.
6. **Website.**
7. **Payments + push + receipts** in test mode.
8. **End-to-end demo:** Sara orders in the app → ticket appears on tablet → Start → Ready → Sara's status screen updates and push arrives → stock and Today numbers change → stamp added.

---

## 12. Quality bar (definition of done)

- Matches the design screen: layout, copy, colors, one primary button.
- Meets the Flutter definition of done in §14.14 for every Flutter change.
- `flutter analyze`, `flutter test` and `npm test` (in `backend/`) all pass with zero issues.
- Tests: domain services ≥ 90 % coverage (slots, costing, stock, loyalty, idempotency); widget tests for each screen state; golden tests for shared widgets; one integration test for the full order flow.
- Accessibility: see §14.9. Touch targets 48×48 dp, labels on icon buttons, WCAG AA contrast, no overflow at 2× text size.
- Performance: customer app cold start < 2.5 s on a mid-range Android; menu loads from cache first.
- Security: no secrets in the repo, rate-limited OTP (5/hour/phone), policies on every staff/owner endpoint, server-side price calculation (never trust client totals).
- Privacy: account deletion works end to end; privacy policy link in app and website.
- Docs: each app has a README (setup, env vars, flavors, demo logins); every non-obvious decision has an ADR.

## 13. Conventions

- Git: see §14.13. `main` protected; branches `feature/<short-name>`, `fix/<short-name>`; small imperative commits; PRs with screenshots for UI changes.
- Dart: see §14 (the Flutter engineering rules). Those rules win over anything else in this file for Flutter code.
- Node.js: ES modules, Node 22+, `node:test` + supertest for tests. Business rules live as pure functions in `backend/src/domain`, screens read view data from `backend/src/services`, routes stay thin. Validate every form and request on the server.
- Naming in UI copy: "Order again", "Pickup", "Stamps", "Coffee Pass", "Sold out" — keep wording identical across apps.
- Ask before: adding a dependency outside this file, changing an ADR, changing an API response shape, or deleting data.

---

## 14. Flutter engineering rules

These rules apply to all Flutter code in `app/`, for people and AI assistants alike. If a rule needs to change, change this file in the same PR. Don't quietly break it.

**Stack:** Flutter 3.41 / Dart 3.11, iOS and Android, Material 3.
**Core choices:** Riverpod for state, GoRouter for navigation, gen-l10n for strings, Dio for HTTP, flutter_screenutil for sizing.

### 14.1 Project structure (feature-first)

Code is grouped by **feature**, not by type. A feature owns its screens, state, models and data access, so you can change or delete it without touching the rest of the app.

```
features/                          # one flat list across all roles
  <feature>/                      # each feature has its own data, domain, and presentation layers
    data/
      <feature>_repository.dart   # talks to API / DB, returns models
      <feature>_dto.dart          # JSON shapes (only if they differ from models)
    domain/
      <entity>.dart               # immutable models, pure business rules
    presentation/
      <feature>_screen.dart
      <feature>_controller.dart   # Riverpod Notifier / AsyncNotifier
      widgets/                    # widgets used only by this feature
```

Layer rules:

| Layer | May import | Must NOT import |
|---|---|---|
| `presentation` | its own `domain`, `data` (via providers), `core` | other features' `presentation` |
| `data` | its own `domain`, `core/network` and `core/storage` | Flutter widgets, `BuildContext` |
| `domain` | only Dart and other `domain` models | Flutter, Dio, Riverpod, `data` |
| `core` | Flutter SDK and approved dependencies | anything in `features/` |

- Roles are enforced through permissions and router redirects. Do not create role sub-folders or separate Flutter projects. One feature can use another only through its **providers or domain models**, never its widgets or screens. Shared widgets live in `app/lib/core/widgets/`.
- Do **not** create catch-all folders like `utils/` or `helpers/` inside a feature. Give the code a real name and home.
- Don't make one big service. Split by domain: `MenuRepository`, `OrderRepository`, `RewardsRepository`, `AuthRepository`.

### 14.2 Naming

- Files: `snake_case.dart`. Classes: `PascalCase`. Variables and functions: `camelCase`. Constants: `camelCase` (no `k` prefix).
- One public widget per file, named after it: `order_card.dart` → `OrderCard`.
- Suffixes say the role: `*Screen`, `*Controller`, `*Repository`, `*Dto`, `*Exception`.
- Providers are named after what they provide: `orderRepositoryProvider`, `activeOrderProvider`, `menuProvider`.
- Booleans read as questions: `isLoading`, `hasCompletedOnboarding`, `isSoldOut`, `canReorder`.

### 14.3 State management (Riverpod)

- Use `Notifier` / `AsyncNotifier`. **Do not** use `StateNotifier`, `ChangeNotifier`, or `setState` for anything shared.
- `setState` is fine for **purely local, ephemeral** UI state: a toggle, an animation controller, a text field focus.
- Async data is exposed as `AsyncValue<T>`. Always handle all states in the UI:

```dart
final orders = ref.watch(pastOrdersProvider);
return switch (orders) {
  AsyncData(:final value) when value.isEmpty => const OrdersEmptyView(),
  AsyncData(:final value) => OrderList(orders: value),
  AsyncError(:final error) => ErrorView(error: error, onRetry: () => ref.invalidate(pastOrdersProvider)),
  _ => const OrdersLoadingView(),
};
```

- `ref.watch` in `build`, `ref.read` in callbacks. Never `ref.read` in `build`.
- Use sealed classes for multi-step flows (sign-in, checkout, order status):

```dart
sealed class SignInState {}
final class SignInPhone extends SignInState {}
final class SignInCode extends SignInState { SignInCode(this.phone, this.resendIn); final String phone; final Duration resendIn; }
final class SignInProfile extends SignInState { SignInProfile(this.isNewUser); final bool isNewUser; }
```

- Controllers hold logic. Widgets only render state and forward user intent: `onTap: () => ref.read(cartControllerProvider.notifier).addItem(item)`.
- Live order updates come from a `StreamProvider` fed by the realtime client in `app/lib/core`, with the 5 s polling fallback inside that client, not in widgets.

### 14.4 Navigation (GoRouter)

- Every route path and name lives in `core/router/routes.dart`. **No string literals** for paths anywhere else.
- Navigate with `context.goNamed(...)` / `context.pushNamed(...)`. Do not use `Navigator.push` with a `MaterialPageRoute`.
- Pass IDs in path parameters (`/orders/:id`), not whole objects. The destination screen loads its own data.
- The customer bottom tabs (Home, Menu, Orders, Account) use `StatefulShellRoute.indexedStack` so each tab keeps its stack and scroll position.
- Redirects (onboarding seen, signed in, guest trying to check out) live in one place: the router's `redirect`, reading from providers.
- Push-notification deep links resolve to named routes (e.g. order ready → `orderStatus` with `id`).

### 14.5 Theming and design tokens

- **Never hardcode** colors, font sizes, spacing or radii in widgets. Use `Theme.of(context)`, `AppSpacing.*` and the color tokens.
  - ❌ `Color(0xFFC8742B)`, `EdgeInsets.all(13)`, `fontSize: 17`
  - ✅ `context.colors.accent`, `EdgeInsets.all(AppSpacing.md)`, `context.text.titleMedium`
- Use the `BuildContext` extensions in `app/lib/core/theme/context_ext.dart`: `context.colors`, `context.text`, `context.l10n`.

**Multiple themes and white-label**
- Every color lives in `AppPalette` (`app_palette.dart`), a `ThemeExtension`. Widgets read `context.colors.*` and **never** `ColorScheme` or hex values directly.
- Palettes: `light` and `barDark`; role shells choose the palette appropriate to their context.
- Brand colors from `brand.json` (ADR-009) override palette accent values at startup. Rebranding needs no widget changes.
- To add a theme: create a palette in `app_palettes.dart`, add a value to `AppThemeId`, add its name to the ARB files. No widget changes.
- `AppTheme.build(palette)` is the only place that turns a palette into `ThemeData`, so component styling stays identical across themes.

**Responsive sizing (flutter_screenutil)**
- Design artboards: **390 × 844** for the customer app, **1194 × 834** for the staff app. Write sizes in design px and scale them:
  - `.w` for horizontal sizes and widths, `.h` for vertical gaps, `.r` for squares, icons and radii, `.sp` for font sizes (already done in the text theme).
- Never scale a minimum touch target down: clamp with `AppSizes.touchTarget` / `AppSizes.minTouchTarget`.
- Customer app on tablets: `AppConfig.designSizeFor` caps scaling at 1.3× and centres content in a 520 px column. No tablet-only customer layouts.
- Content that can grow (menus, order lists, long names) goes in a scrolling body that centres when short. Inside a `Row`, anything that can grow must be `Expanded`/`Flexible` (with `FittedBox` for big numbers such as totals and shelf codes).
- Every screen is covered by `app/test/responsive/responsive_test.dart`: 6 devices (320×568 through iPad) × text 1.0 / 1.3 / 2.0. Add each new screen to it.

### 14.6 Strings and localization

- **Every user-facing string goes in `lib/l10n/app_en.arb` from day one.** No string literals in widgets, including button labels, errors and empty states.
- Access it with `context.l10n.cartPayButton`.
- Key naming: `<feature><Thing><Role>` → `cartPayButton`, `accountDeleteConfirmTitle`, `menuSoldOutLabel`.
- When another language is added (Urdu is planned, RTL), every key goes into **every** ARB file in the same change.
- Use `intl` for dates, times, numbers and money. Never format by hand. Money is stored in minor units (ADR-012) and formatted with the branch currency.

### 14.7 Models and data

- Domain models are **immutable**: `final` fields, `const` constructors, `copyWith`. Use `freezed` once models have more than ~4 fields or need unions. Otherwise write them by hand.
- JSON lives in the `data` layer (`fromJson` / `toJson` or `json_serializable`). Domain models don't know about JSON if the API shape differs.
- Repositories expose an **abstract interface** plus one implementation, so tests and offline mocks can swap it:

```dart
abstract interface class OrderRepository {
  Future<Order> placeOrder(OrderDraft draft, {required String idempotencyKey});
  Future<List<Order>> fetchPast({int page = 1});
}
final orderRepositoryProvider = Provider<OrderRepository>((ref) => ApiOrderRepository(ref.watch(apiClientProvider)));
```

- Use records for small multi-value returns (`(int stamps, int rewardsReady)`) instead of throwaway classes.
- Units are explicit in names: `priceMinor`, `prepSeconds`, `qtyMl`, `pickupAt`. Convert for display only in the UI layer.

### 14.8 Networking and errors

- One Dio instance in `app/lib/core/network` (`api_client.dart`): 30 s connect and 30 s receive timeouts, an auth interceptor, a logging interceptor (debug builds only), and retry with exponential backoff for idempotent requests (GETs and any request carrying an `Idempotency-Key`).
- Repositories catch `DioException` and rethrow a typed `sealed class ApiException` (`NetworkException`, `UnauthorizedException`, `SlotFullException`, `SoldOutException`, `ServerException`, …) mapped from the API error `code` (§7).
- **Never show raw server or exception messages to users.** Map `ApiException` to a localized message in the UI.
- No `catch (e) {}` that swallows errors. Either handle the error meaningfully or let it propagate to `AsyncError`.
- Never log tokens, OTP codes, phone numbers, card data or other personal data.

### 14.9 Widgets and UI

- Prefer `StatelessWidget` / `ConsumerWidget`. Use a `Stateful` variant only when you own controllers (animation, text, scroll), and **always** dispose them.
- `const` everywhere it compiles.
- Keep `build` methods short (~60 lines). Extract **widget classes**, not `_buildX()` methods.
- Every async screen has **loading, empty, error and success** states. No blank screens.
- Wrap screens in `SafeArea`. Use `CustomScrollView` + slivers for complex scrolling (menu, order history).
- Forms: one `FocusNode` per field, `TextInputAction.next` / `.done`, validation messages from l10n.
- After an `await`, check `if (!context.mounted) return;` before using `context`.

**Accessibility (required)**
- Touch targets are at least **48×48 dp**.
- Every icon-only button has a `tooltip` or `semanticLabel`.
- Text meets WCAG AA contrast in every palette (customer light and staff dark).
- Never convey meaning by color alone. Pair it with an icon or text (sold out, full pickup slots, late tickets, below-target margin).
- Respect the system text scale. Layouts must not overflow at 2× text size (checked by the responsive test).

### 14.10 Testing

`app/test/` mirrors `app/lib/`. A change isn't done until it has tests:

| What | Test type | Minimum |
|---|---|---|
| Domain logic (cart totals, slot rules, stamps) | unit | every branch |
| Controllers / notifiers | unit with `ProviderContainer` + fake repos | each state transition |
| Repositories | unit with mocked Dio | success + each error mapping |
| Screens | widget | renders, loading, empty, error, main interaction |
| Shared widgets in `core/widgets` | widget (+ golden) | renders + interaction |
| Full order flow | integration (`integration_test`) | order → ready → status updates |

- Override providers with fakes. Never hit the real network in tests.
- Use `mocktail` for mocks.
- Find widgets by `Key` or semantics label, not by fragile text where avoidable.

### 14.11 Code style and lint

- `analysis_options.yaml` extends `flutter_lints`. **`flutter analyze` must report zero issues** before merging.
- Keep these on: `prefer_const_constructors`, `require_trailing_commas`, `avoid_print`, `prefer_final_locals`, `unawaited_futures`.
- Run `dart format` **only on files you changed**, never on the whole `lib/` folder, so diffs stay small and reviewable.
- Files stay **under 500 lines**. Split by responsibility before you hit it.
- No `print`. Use `debugPrint` or a logger, and never log in release builds.
- No dead code or commented-out blocks. Git remembers.
- Comments explain **why**, not what.

### 14.12 Dependencies

- Add a package only when it solves a real current need. Prefer the Flutter SDK, then well-maintained `pub.dev` packages (verified publisher, recent releases).
- Pin with caret versions (`^x.y.z`) and commit `pubspec.lock`.
- Wrap third-party SDKs (payments, push, printers, analytics) behind interfaces in `app/lib/core` so they can be swapped and mocked (ADR-010).
- Approved list: `flutter_riverpod`, `riverpod_annotation`, `go_router`, `dio`, `freezed`, `json_serializable`, `flutter_screenutil`, `intl`, `drift` (staff), `firebase_messaging`, `mocktail`, `shared_preferences`, `flutter_secure_storage`, `url_launcher`. Backend: `express`, `ejs`, `mysql2`, `ws`, `supertest`. Anything else: ask first.

### 14.13 Git workflow

- Branch from `main`: `feature/<short-name>`, `fix/<short-name>`.
- Small commits in the imperative mood: `Add pickup slot picker to checkout`.
- Before pushing, run:

```bash
flutter analyze && flutter test
```

- Never commit secrets (`.env`, API keys, `google-services.json` / `GoogleService-Info.plist` with real prod keys). Use `--dart-define` / `--dart-define-from-file` for config.

### 14.14 Definition of done (Flutter)

A change is done when:

- [ ] It follows the folder and layer rules above
- [ ] Has no hardcoded colors, spacing or user-facing strings
- [ ] Handles loading, empty and error states
- [ ] Meets the accessibility checklist
- [ ] Has tests written and passing (`flutter test`)
- [ ] Reports zero issues from `flutter analyze`
- [ ] Matches its design screen (§0) and works on a small phone and a large one (staff app: on the supported tablets)
- [ ] Is added to the responsive test
