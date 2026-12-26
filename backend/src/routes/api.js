import express, { Router } from 'express';
import { AppError, forbidden, invalid, unauthenticated } from '../errors.js';
import * as auth from '../services/auth.js';
import { getBranch, listBranches, setOrderingMode, slotsFor } from '../services/branches.js';
import { loadCategories, loadItems } from '../services/catalog.js';
import * as customers from '../services/customers.js';
import { rewardsView } from '../services/loyalty.js';
import { listNotifications, markRead } from '../services/notifications.js';
import * as orders from '../services/orders.js';
import { businessDate, closeDay, dayReport } from '../services/reports.js';
import { clock, myShifts } from '../services/staff.js';
import { setSoldOut } from '../services/stock.js';

/** REST API for the app and the website, INSTRUCTIONS.md §7. */
export function apiRouter(ctx) {
  const router = Router();
  router.use(express.json({ limit: '100kb' }));
  router.use((req, res, next) => {
    res.set('Cache-Control', 'no-store');
    req.body ??= {};
    next();
  });
  router.use(async (req, res, next) => {
    const header = req.get('authorization') ?? '';
    req.token = header.startsWith('Bearer ') ? header.slice(7) : null;
    req.user = await auth.userForToken(ctx, req.token, 'api');
    // A bad token is an error even on public routes, so the app can end the session.
    if (req.token && !req.user) throw unauthenticated('Please sign in again');
    next();
  });

  const signedIn = (req, res, next) => next(req.user ? undefined : unauthenticated());
  const customer = [signedIn, (req, res, next) => next(req.user.role === 'customer' ? undefined : forbidden('Use a customer account for this'))];
  const staff = [signedIn, (req, res, next) => next(auth.isStaffRole(req.user.role) ? undefined : forbidden())];

  /** Staff work at their own branch; owners may name another one. */
  const staffBranch = async (req) => {
    const wanted = Number(req.query.branch_id ?? req.body.branch_id) || null;
    if (req.user.role !== 'owner' && wanted && wanted !== req.user.branchId) throw forbidden('That isn’t your branch');
    const id = req.user.role === 'owner' ? wanted ?? req.user.branchId ?? 1 : req.user.branchId;
    if (!id) throw forbidden('Ask the owner to assign you to a branch');
    return getBranch(ctx, id);
  };

  router.get('/health', async (req, res) => {
    await ctx.db.one('SELECT 1');
    res.json({ ok: true });
  });

  // ---- Sign in ----
  const perAddress = limiter(20, 3600000);
  router.post('/auth/otp/request', perAddress, async (req, res) => {
    await auth.requestCode(ctx, req.body.phone);
    res.status(202).json({ sent: true });
  });
  router.post('/auth/otp/verify', async (req, res) => {
    const { token, user, isNew } = await auth.verifyCode(ctx, req.body.phone, req.body.code);
    res.json({ token, user: customers.userView(user), is_new: isNew });
  });
  router.post('/auth/logout', signedIn, async (req, res) => {
    await auth.revokeToken(ctx, req.token);
    res.status(204).end();
  });

  // ---- Me ----
  router.get('/me', signedIn, (req, res) => res.json({ user: customers.userView(req.user) }));
  router.patch('/me', signedIn, async (req, res) => {
    res.json({ user: customers.userView(await customers.updateMe(ctx, req.user, req.body)) });
  });
  router.delete('/me', customer, async (req, res) => {
    if (req.body.confirm !== true) throw invalid('Confirm that you want to delete your account', { confirm: ['Required'] });
    await customers.deleteAccount(ctx, req.user);
    res.status(204).end();
  });
  router.get('/me/rewards', customer, async (req, res) => {
    const view = await rewardsView(ctx, req.user.id);
    res.json({
      stamps: view.stamps, goal: view.goal, referral_code: view.referralCode,
      rewards: view.rewards.map((r) => ({ id: r.id, type: r.type, title: r.title, detail: r.detail, expires_at: r.expiresAt })),
    });
  });
  router.get('/me/notifications', customer, async (req, res) => res.json({ notifications: await listNotifications(ctx, req.user.id) }));
  router.post('/me/notifications/read', customer, async (req, res) => {
    await markRead(ctx, req.user.id);
    res.status(204).end();
  });
  router.post('/me/support', customer, async (req, res) => {
    await customers.reportProblem(ctx, req.user, req.body);
    res.status(201).json({ received: true });
  });
  router.get('/me/subscriptions', customer, async (req, res) => {
    const rows = await customers.listBeanSubscriptions(ctx, req.user);
    res.json({ subscriptions: rows.map((s) => ({ ...s, price: Math.round((s.full_price * (10000 - ctx.brand.beansDiscountBp)) / 10000) })) });
  });
  router.post('/me/subscriptions', customer, async (req, res) => {
    await customers.subscribeBeans(ctx, req.user, req.body);
    res.status(201).json({ subscribed: true });
  });
  router.delete('/me/subscriptions/:id', customer, async (req, res) => {
    await customers.cancelBeanSubscription(ctx, req.user, req.params.id);
    res.status(204).end();
  });

  // ---- Branches, menu, slots ----
  router.get('/branches', async (req, res) => {
    const branches = await listBranches(ctx);
    res.json({
      branches: branches.map((b) => ({
        id: b.id, name: b.name, area: b.area, address: b.address, phone: b.phone, map_url: b.mapUrl, timezone: b.timezone,
        is_open: b.isOpen, closes_at: b.closesAt, hours: b.hoursSummary, wait_minutes: b.waitMinutes, app_ordering_mode: b.orderingMode,
      })),
    });
  });
  router.get('/menu', async (req, res) => {
    const branch = await getBranch(ctx, req.query.branch_id);
    const channel = ['app', 'web', 'counter'].includes(req.query.channel) ? req.query.channel : 'app';
    const items = await loadItems(ctx.db, { branchId: branch.id, channel });
    const used = new Set(items.map((i) => i.categoryId));
    res.json({
      currency: ctx.brand.currency,
      tax_rate_bp: ctx.brand.taxRateBp,
      categories: (await loadCategories(ctx.db)).filter((c) => used.has(c.id)).map((c) => ({ id: c.id, name: c.name })),
      items: items.map((i) => ({
        id: i.id, category_id: i.categoryId, name: i.name, description: i.description, long_description: i.longDescription, kind: i.kind,
        price: i.price, sold_out: i.soldOut, is_popular: i.isPopular,
        groups: i.groups.map((g) => ({
          id: g.id, name: g.name, role: g.role, max: g.maxChoices,
          choices: g.choices.map((c) => ({ id: c.id, name: c.name, detail: c.detail, price_delta: c.priceDelta, is_default: c.isDefault })),
        })),
      })),
    });
  });
  router.get('/slots', async (req, res) => {
    const branch = await getBranch(ctx, req.query.branch_id);
    res.json({ slots: slotsFor(branch, ctx.now()).map((s) => ({ start: s.start, full: s.full })) });
  });

  // ---- Customer orders ----
  router.post('/orders', customer, async (req, res) => {
    const channel = req.body.channel === 'web' ? 'web' : 'app';
    const key = req.get('idempotency-key');
    if (!key) throw invalid('Send an Idempotency-Key header', { idempotency_key: ['Required'] });
    const { branch_id, lines, pickup_at, reward_id } = req.body;
    res.status(201).json({ order: await orders.placeOrder(ctx, { userId: req.user.id }, { branch_id, lines, pickup_at, reward_id, channel }, key) });
  });
  router.get('/orders', customer, async (req, res) => {
    const page = Math.max(1, Math.trunc(Number(req.query.page)) || 1);
    const result = await orders.listCustomerOrders(ctx, req.user.id, { status: req.query.status, page });
    res.json({ orders: result.orders, has_more: result.hasMore });
  });
  const own = async (req) => {
    const order = await orders.getOrder(ctx, req.params.id);
    // Someone else's order looks the same as one that doesn't exist.
    if (order.customer_id !== req.user.id) throw new AppError(404, 'NOT_FOUND', 'Order not found');
    return order;
  };
  router.get('/orders/:id', customer, async (req, res) => res.json({ order: await own(req) }));
  router.post('/orders/:id/late', customer, async (req, res) => res.json({ order: await orders.delayOrder(ctx, req.user.id, req.params.id) }));

  // ---- Staff ----
  router.get('/staff/queue', staff, async (req, res) => res.json({ orders: await orders.branchQueue(ctx, (await staffBranch(req)).id) }));
  router.post('/staff/orders', staff, async (req, res) => {
    const branch = await staffBranch(req);
    const key = req.get('idempotency-key');
    if (!key) throw invalid('Send an Idempotency-Key header', { idempotency_key: ['Required'] });
    const { lines, tip_percent, payment_method, customer_name, table_label, member_id, reward_id } = req.body;
    if (member_id) {
      const member = await ctx.db.one("SELECT id FROM users WHERE id = ? AND role = 'customer' AND deleted_at IS NULL", [Number(member_id) || 0]);
      if (!member) throw invalid('That loyalty member no longer exists', { member_id: ['Unknown'] });
    }
    const order = await orders.placeOrder(
      ctx, { staffId: req.user.id, userId: Number(member_id) || undefined },
      { branch_id: branch.id, channel: table_label ? 'table' : 'counter', lines, tip_percent, payment_method, customer_name, table_label, reward_id },
      key,
    );
    res.status(201).json({ order });
  });
  router.post('/staff/orders/:id/status', staff, async (req, res) => {
    if (!['making', 'ready', 'picked_up', 'cancelled'].includes(req.body.status)) throw invalid('Unknown status', { status: ['Unknown'] });
    const order = req.body.status === 'cancelled'
      ? await orders.cancelOrder(ctx, req.user, req.params.id, { reason: req.body.reason, managerPin: req.body.manager_pin })
      : await orders.setOrderStatus(ctx, req.user, req.params.id, req.body.status, { paymentMethod: req.body.payment_method });
    res.json({ order });
  });
  router.post('/staff/branch/mode', staff, async (req, res) => {
    const branch = await staffBranch(req);
    await setOrderingMode(ctx, branch.id, req.body.mode);
    res.json({ mode: req.body.mode });
  });
  router.post('/staff/items/:id/sold-out', staff, async (req, res) => {
    const branch = await staffBranch(req);
    if (typeof req.body.sold_out !== 'boolean') throw invalid('Say if the item is sold out', { sold_out: ['Required'] });
    await setSoldOut(ctx, branch.id, Number(req.params.id) || 0, req.body.sold_out);
    res.json({ sold_out: req.body.sold_out });
  });
  router.get('/staff/members', staff, async (req, res) => res.json({ member: await customers.findMember(ctx, req.query.phone) }));
  router.post('/staff/clock', staff, async (req, res) => {
    const branch = await staffBranch(req);
    res.json(await clock(ctx, branch.id, { type: req.body.type, pin: req.body.pin }));
  });
  router.get('/staff/shifts', staff, async (req, res) => res.json({ shifts: await myShifts(ctx, req.user) }));
  const dayView = (r) => ({
    date: r.date, orders: r.orders, sales: r.sales, tips: r.tips, refunds: r.refunds, cash: r.cash, card: r.card, qr: r.qr,
    open_orders: r.openOrders, is_closed: Boolean(r.closed), counted_cash: r.closed?.counted_cash ?? null,
  });
  router.get('/staff/day', staff, async (req, res) => {
    const branch = await staffBranch(req);
    res.json({ day: dayView(await dayReport(ctx, branch, businessDate(ctx, branch))) });
  });
  router.post('/staff/day/close', staff, async (req, res) => {
    const branch = await staffBranch(req);
    await closeDay(ctx, branch, req.user, { countedCash: req.body.counted_cash, note: req.body.note });
    res.json({ day: dayView(await dayReport(ctx, branch, businessDate(ctx, branch))) });
  });

  router.use((req, res) => {
    throw new AppError(404, 'NOT_FOUND', 'No such endpoint');
  });
  router.use((error, req, res, _next) => {
    let failure = error;
    if (!(error instanceof AppError)) {
      if (error.type === 'entity.parse.failed' || error.type === 'entity.too.large') failure = invalid('The request body isn’t valid JSON');
      else {
        console.error(`${req.method} ${req.path} failed:`, error);
        failure = new AppError(500, 'SERVER_ERROR', 'Something went wrong on our side');
      }
    }
    res.status(failure.status).json({ error: { code: failure.code, message: failure.message, fields: failure.fields } });
  });
  return router;
}

/** Caps requests per network address, so nobody can make the café text thousands of numbers. */
function limiter(max, windowMs) {
  const hits = new Map();
  return (req, res, next) => {
    const now = Date.now();
    if (hits.size > 5000) for (const [ip, times] of hits) if (times.at(-1) < now - windowMs) hits.delete(ip);
    const recent = (hits.get(req.ip) ?? []).filter((t) => t > now - windowMs);
    if (recent.length >= max) return next(new AppError(429, 'RATE_LIMITED', 'Too many tries. Wait a while and try again.'));
    recent.push(now);
    hits.set(req.ip, recent);
    next();
  };
}
