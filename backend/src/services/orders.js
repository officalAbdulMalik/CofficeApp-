import { AppError, forbidden, invalid, notFound } from '../errors.js';
import { randomHex } from '../domain/crypto.js';
import { orderTotals, priceItem, PricingError } from '../domain/pricing.js';
import { REFERRAL_STAMPS, stampsEarned } from '../domain/loyalty.js';
import { isFull, SLOT_MS, slotStart } from '../domain/slots.js';
import { asapFor, earliestPickup, getBranch } from './branches.js';
import { loadIngredients, loadItems } from './catalog.js';
import { addStamps } from './loyalty.js';
import { notify } from './notifications.js';
import { takeOrderStock } from './stock.js';
import { verifyManagerPin } from './staff.js';

const NEXT = { new: 'making', making: 'ready', ready: 'picked_up' };
const METHODS = ['cash', 'card', 'qr'];
const SHELVES = Array.from({ length: 10 }, (_, i) => `B${11 + i}`);
const MAX_OPEN_ORDERS = 3;
const json = (v) => (typeof v === 'string' ? JSON.parse(v) : v);

const SELECT = `SELECT o.*, b.area, p.status AS payment_status, p.method AS payment_method
  FROM orders o JOIN branches b ON b.id = o.branch_id LEFT JOIN payments p ON p.order_id = o.id`;

async function loadOrderItems(db, orderIds) {
  const byOrder = new Map(orderIds.map((id) => [id, []]));
  if (orderIds.length === 0) return byOrder;
  for (const r of await db.all('SELECT * FROM order_items WHERE order_id IN (?) ORDER BY id', [orderIds])) {
    byOrder.get(r.order_id).push({ ...r, is_drink: Boolean(r.is_drink), modifiers: json(r.modifiers_json) });
  }
  return byOrder;
}

/** The order as the API sends it. */
function orderView(ctx, o, items) {
  const lines = items.map((i) => ({
    item_id: i.item_id, name: i.name, qty: i.qty, unit_price: i.unit_price, is_drink: i.is_drink, choices: i.modifiers.choices,
  }));
  return {
    id: o.id,
    code: o.code,
    receipt_url: `${ctx.config.publicUrl}/receipt/${o.public_token}`,
    tracking_url: `${ctx.config.publicUrl}/track/${o.public_token}`,
    branch: { id: o.branch_id, name: `${ctx.brand.shortName} · ${o.area}` },
    customer_id: o.user_id,
    customer_name: o.customer_name,
    channel: o.channel,
    table_label: o.table_label,
    status: o.status,
    pickup_at: o.pickup_at,
    late_minutes: o.late_minutes,
    placed_at: o.created_at,
    status_changed_at: o.status_changed_at,
    shelf_code: o.shelf_code,
    cancel_reason: o.cancel_reason,
    lines,
    subtotal: o.subtotal,
    discount: o.discount,
    tax: o.tax,
    tip: o.tip,
    total: o.total,
    used_reward: o.reward_id !== null,
    payment: { status: o.payment_status, method: o.payment_method },
    stamps_earned: o.status === 'picked_up' && o.user_id ? stampsEarned(items.map((i) => ({ isDrink: i.is_drink, qty: i.qty })), o.reward_id !== null) : 0,
  };
}

async function views(ctx, db, rows) {
  const items = await loadOrderItems(db, rows.map((r) => r.id));
  return rows.map((r) => orderView(ctx, r, items.get(r.id)));
}

export async function getOrder(ctx, id, db = ctx.db) {
  const row = await db.one(`${SELECT} WHERE o.id = ?`, [Number(id) || 0]);
  if (!row) throw notFound('Order not found');
  return (await views(ctx, db, [row]))[0];
}

export async function getOrderByToken(ctx, token) {
  const row = await ctx.db.one(`${SELECT} WHERE o.public_token = ?`, [String(token)]);
  if (!row) throw notFound('Order not found');
  return (await views(ctx, ctx.db, [row]))[0];
}

/** A customer's orders, newest first. `status` is active, past or all. */
export async function listCustomerOrders(ctx, userId, { status = 'all', page = 1, perPage = 20 } = {}) {
  const filter = { active: "AND o.status IN ('new','making','ready')", past: "AND o.status IN ('picked_up','cancelled')" }[status] ?? '';
  const rows = await ctx.db.all(`${SELECT} WHERE o.user_id = ? ${filter} ORDER BY o.created_at DESC, o.id DESC LIMIT ? OFFSET ?`, [
    userId, perPage + 1, (page - 1) * perPage,
  ]);
  return { orders: await views(ctx, ctx.db, rows.slice(0, perPage)), hasMore: rows.length > perPage };
}

/** Tickets waiting at a branch, oldest first. */
export async function branchQueue(ctx, branchId) {
  const rows = await ctx.db.all(`${SELECT} WHERE o.branch_id = ? AND o.status IN ('new','making','ready') ORDER BY o.created_at, o.id`, [branchId]);
  return views(ctx, ctx.db, rows);
}

/** Checks each requested line against the branch menu and prices it. */
async function priceLines(db, branchId, channel, lines) {
  if (!Array.isArray(lines) || lines.length === 0) throw invalid('Your cart is empty', { lines: ['Add at least one item'] });
  if (lines.length > 50) throw invalid('That order has too many lines');
  const items = new Map((await loadItems(db, { branchId, channel })).map((i) => [i.id, i]));
  const ingredients = await loadIngredients(db);
  const soldOut = [];
  const priced = lines.map((line) => {
    const qty = Number(line?.qty ?? 1);
    if (!Number.isInteger(qty) || qty < 1 || qty > 50) throw invalid('Quantities go from 1 to 50', { lines: ['Bad quantity'] });
    const item = items.get(Number(line.item_id));
    if (!item || item.soldOut) {
      soldOut.push(Number(line.item_id));
      return null;
    }
    try {
      const p = priceItem(item, Array.isArray(line.choice_ids) ? line.choice_ids.map(Number) : [], ingredients);
      return { item, qty, ...p, isDrink: item.isDrink };
    } catch (error) {
      if (!(error instanceof PricingError)) throw error;
      throw invalid(`${item.name}: ${error.message}`, { lines: [error.message] });
    }
  });
  if (soldOut.length > 0) throw new AppError(409, 'SOLD_OUT', 'Something in your cart just sold out', { item_ids: soldOut });
  return priced;
}

function pickupTime(branch, requested, now) {
  if (!branch.isOpen) throw new AppError(409, 'BRANCH_CLOSED', 'This branch is closed right now');
  if (branch.orderingMode === 'off') throw new AppError(409, 'ORDERING_PAUSED', 'App orders are paused. Back soon!');
  let at;
  if (requested) {
    at = new Date(requested);
    if (Number.isNaN(at.getTime())) throw invalid('Pick a pickup time', { pickup_at: ['Not a time'] });
    at = new Date(slotStart(at));
    // One slot of slack covers the time spent looking at the cart.
    const tooSoon = at.getTime() < earliestPickup(branch, now).getTime() - SLOT_MS;
    if (tooSoon || isFull(branch.loads, at, branch.capacity)) {
      throw new AppError(409, 'SLOT_FULL', 'That pickup time just filled up. Pick another one.');
    }
  } else {
    at = asapFor(branch, now);
  }
  if (at >= branch.closesAt) throw new AppError(409, 'BRANCH_CLOSED', 'The bar closes before that order would be ready');
  return at;
}

/**
 * Places an order on the branch queue. The server decides every price.
 * @param {{userId?: number, staffId?: number}} actor
 * @param {object} input branch_id, channel, lines, pickup_at, reward_id, tip_percent, payment_method, customer_name, table_label
 * @param {object} [options] `discountBp` and `isAutomatic` are for orders the server places itself (bean subscriptions)
 */
export async function placeOrder(ctx, actor, input, idempotencyKey, { discountBp = 0, isAutomatic = false } = {}) {
  const isCounter = input.channel === 'counter' || input.channel === 'table';
  const key = idempotencyKey ? `${isCounter ? `s${actor.staffId}` : `u${actor.userId}`}:${String(idempotencyKey).slice(0, 80)}` : null;
  const tip = Number(input.tip_percent ?? 0);
  if (![0, 5, 10, 15].includes(tip)) throw invalid('Tips are 0, 5, 10 or 15%', { tip_percent: ['Unknown tip'] });
  if (isCounter && !METHODS.includes(input.payment_method)) throw invalid('Pick card, cash or QR', { payment_method: ['Required'] });

  const orderId = await ctx.db.tx(async (db) => {
    // Locking the branch puts orders in line, so a slot can't be sold twice.
    const branch = await getBranch(ctx, input.branch_id, { db, lock: true });
    if (key) {
      const existing = await db.one('SELECT id FROM orders WHERE idempotency_key = ?', [key]);
      if (existing) return existing.id;
    }
    const now = ctx.now();
    const lines = await priceLines(db, branch.id, input.channel, input.lines);
    if (discountBp) for (const l of lines) l.unitPrice = Math.round((l.unitPrice * (10000 - discountBp)) / 10000);
    const pickupAt = isCounter ? new Date(Math.min(now.getTime() + branch.waitMinutes * 60000, now.getTime() + 3600000)) : pickupTime(branch, input.pickup_at, now);

    const user = actor.userId ? await db.one('SELECT * FROM users WHERE id = ? AND deleted_at IS NULL', [actor.userId]) : null;
    if (actor.userId && !user) throw notFound('Customer not found');
    if (!isCounter && !isAutomatic) {
      const open = await db.one(
        `SELECT COUNT(*) AS n FROM orders o JOIN payments p ON p.order_id = o.id
         WHERE o.user_id = ? AND o.status IN ('new','making','ready') AND p.status = 'pending'`,
        [user.id],
      );
      if (open.n >= MAX_OPEN_ORDERS) throw new AppError(409, 'TOO_MANY_OPEN_ORDERS', 'Pick up your open orders before placing another one');
    }

    let rewardId = null;
    if (input.reward_id) {
      const reward = user && (await db.one(
        'SELECT id FROM rewards WHERE id = ? AND user_id = ? AND used_at IS NULL AND (expires_at IS NULL OR expires_at > ?) FOR UPDATE',
        [Number(input.reward_id), user.id, now],
      ));
      if (!reward) throw new AppError(409, 'REWARD_UNAVAILABLE', 'That reward was already used or has expired');
      if (!lines.some((l) => l.isDrink)) throw invalid('Add a drink to use your free drink reward');
      rewardId = reward.id;
    }
    const totals = orderTotals(lines, { taxRateBp: ctx.brand.taxRateBp, tipPercent: isCounter ? tip : 0, hasReward: rewardId !== null });

    const seq = (await db.one('SELECT last_order_number AS n FROM branches WHERE id = ?', [branch.id])).n % 999 + 1;
    await db.run('UPDATE branches SET last_order_number = ? WHERE id = ?', [seq, branch.id]);
    const prefix = { app: 'A', web: 'W', counter: 'C', table: 'T' }[input.channel];
    const name = String((user?.name || input.customer_name) ?? '').trim().slice(0, 80) || 'Guest';
    const { insertId } = await db.run(
      `INSERT INTO orders (code, public_token, branch_id, user_id, customer_name, channel, table_label, pickup_at, subtotal, discount, tax, tip, total,
        reward_id, idempotency_key, created_at, status_changed_at) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)`,
      [`${prefix}-${String(seq).padStart(3, '0')}`, randomHex(16), branch.id, user?.id ?? null, name, input.channel,
        input.channel === 'table' ? String(input.table_label ?? '').trim().slice(0, 30) || null : null, pickupAt,
        totals.subtotal, totals.discount, totals.tax, totals.tip, totals.total, rewardId, key, now, now],
    );
    for (const l of lines) {
      await db.run(
        'INSERT INTO order_items (order_id, item_id, name, qty, unit_price, unit_cost, prep_seconds, is_drink, modifiers_json) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)',
        [insertId, l.item.id, l.item.name, l.qty, l.unitPrice, l.unitCost, l.item.prepSeconds, l.isDrink ? 1 : 0,
          JSON.stringify({ choices: l.choices.map((c) => ({ id: c.id, name: c.name, role: c.role })), usage: l.usage })],
      );
    }
    if (rewardId) await db.run('UPDATE rewards SET used_at = ? WHERE id = ?', [now, rewardId]);
    const paidNow = isCounter || totals.total === 0;
    await db.run('INSERT INTO payments (order_id, gateway, method, status, amount, paid_at) VALUES (?, ?, ?, ?, ?, ?)', [
      insertId, 'counter', totals.total === 0 ? 'reward' : isCounter ? input.payment_method : null,
      paidNow ? 'paid' : 'pending', totals.total, paidNow ? now : null,
    ]);
    return insertId;
  });
  const order = await getOrder(ctx, orderId);
  announce(ctx, order);
  return order;
}

function announce(ctx, order) {
  ctx.realtime.publish(`branch:${order.branch.id}`, 'orders');
  ctx.realtime.publish('public', 'branches');
  if (order.customer_id) ctx.realtime.publish(`user:${order.customer_id}`, 'orders');
  ctx.realtime.publish(`order:${order.tracking_url.split('/').pop()}`, 'orders');
}

async function lockOrder(db, id, staff) {
  const order = await db.one('SELECT * FROM orders WHERE id = ? FOR UPDATE', [Number(id) || 0]);
  if (!order) throw notFound('Order not found');
  if (staff.role !== 'owner' && staff.branchId !== order.branch_id) throw forbidden('That order belongs to another branch');
  return order;
}

/** Moves a ticket one step along new → making → ready → picked up (§6.4). */
export async function setOrderStatus(ctx, staff, id, status, { paymentMethod = null } = {}) {
  await ctx.db.tx(async (db) => {
    const order = await lockOrder(db, id, staff);
    if (order.status === status) return; // a second tap, or a retry
    if (NEXT[order.status] !== status) {
      throw new AppError(409, 'BAD_STATUS', `An order that is ${order.status.replace('_', ' ')} can’t move to ${String(status).replace('_', ' ')}`);
    }
    const now = ctx.now();
    const items = (await loadOrderItems(db, [order.id])).get(order.id);
    let shelf = order.shelf_code;

    if (status === 'ready') {
      const taken = await db.all("SELECT shelf_code FROM orders WHERE branch_id = ? AND status = 'ready' AND shelf_code IS NOT NULL", [order.branch_id]);
      const used = new Set(taken.map((t) => t.shelf_code));
      shelf = SHELVES.find((s) => !used.has(s)) ?? null;
      if (order.channel === 'counter' || order.channel === 'table') await takeOrderStock(ctx, db, order, items, staff.id);
    }
    if (status === 'picked_up') {
      const payment = await db.one('SELECT * FROM payments WHERE order_id = ?', [order.id]);
      if (payment.status === 'pending') {
        if (!METHODS.includes(paymentMethod)) throw new AppError(409, 'PAYMENT_REQUIRED', 'Take payment before handing this over', { total: [String(order.total)] });
        await db.run("UPDATE payments SET status = 'paid', method = ?, paid_at = ? WHERE order_id = ?", [paymentMethod, now, order.id]);
      }
      await takeOrderStock(ctx, db, order, items, staff.id);
    }
    await db.run('UPDATE orders SET status = ?, status_changed_at = ?, shelf_code = ?, picked_up_at = ? WHERE id = ?', [
      status, now, shelf, status === 'picked_up' ? now : null, order.id,
    ]);

    if (status === 'ready' && order.user_id) {
      const user = await db.one('SELECT order_notifications FROM users WHERE id = ?', [order.user_id]);
      if (user.order_notifications) {
        await notify(ctx, db, order.user_id, {
          type: 'order_ready', title: `Order ${order.code} is ready`, body: shelf ? `It’s on shelf ${shelf}.` : 'Ask for it at the bar.', orderId: order.id,
        });
      }
    }
    if (status === 'picked_up' && order.user_id) await rewardVisit(ctx, db, order, items);
  });
  const order = await getOrder(ctx, id);
  announce(ctx, order);
  return order;
}

/** Stamps for the order, and the referral bonus after a friend's first paid order. */
async function rewardVisit(ctx, db, order, items) {
  const earned = stampsEarned(items.map((i) => ({ isDrink: i.is_drink, qty: i.qty })), order.reward_id !== null);
  await addStamps(ctx, db, order.user_id, earned, 'order', order.id);
  if (order.total === 0) return;
  const user = await db.one('SELECT referred_by, referral_paid FROM users WHERE id = ?', [order.user_id]);
  if (!user.referred_by || user.referral_paid) return;
  await db.run('UPDATE users SET referral_paid = 1 WHERE id = ?', [order.user_id]);
  await addStamps(ctx, db, order.user_id, REFERRAL_STAMPS, 'referral', order.id);
  await addStamps(ctx, db, user.referred_by, REFERRAL_STAMPS, 'referral', order.id);
}

/** Cancels an order. Giving money back needs a manager's PIN (§9). */
export async function cancelOrder(ctx, staff, id, { reason, managerPin }) {
  const why = String(reason ?? '').trim().slice(0, 160);
  if (!why) throw invalid('Say why the order is cancelled', { reason: ['Required'] });
  await ctx.db.tx(async (db) => {
    const order = await lockOrder(db, id, staff);
    if (order.status === 'cancelled') return;
    const payment = await db.one('SELECT * FROM payments WHERE order_id = ?', [order.id]);
    const isRefund = payment.status === 'paid' && payment.amount > 0;
    if (isRefund && !['manager', 'owner'].includes(staff.role)) await verifyManagerPin(ctx, order.branch_id, managerPin);
    const now = ctx.now();
    await db.run("UPDATE orders SET status = 'cancelled', cancel_reason = ?, status_changed_at = ? WHERE id = ?", [why, now, order.id]);
    await db.run('UPDATE payments SET status = ? WHERE order_id = ?', [isRefund ? 'refunded' : 'void', order.id]);
    if (order.reward_id) await db.run('UPDATE rewards SET used_at = NULL WHERE id = ?', [order.reward_id]);
    if (order.status === 'picked_up' && order.user_id) {
      const items = (await loadOrderItems(db, [order.id])).get(order.id);
      const earned = stampsEarned(items.map((i) => ({ isDrink: i.is_drink, qty: i.qty })), order.reward_id !== null);
      await addStamps(ctx, db, order.user_id, -earned, 'order', order.id);
    }
    if (order.user_id) {
      await notify(ctx, db, order.user_id, { type: 'order_cancelled', title: `Order ${order.code} was cancelled`, body: why, orderId: order.id });
    }
  });
  const order = await getOrder(ctx, id);
  announce(ctx, order);
  return order;
}

/** "I'm running late": moves pickup back 10 minutes and shows on the bar ticket. */
export async function delayOrder(ctx, userId, id) {
  await ctx.db.tx(async (db) => {
    const order = await db.one('SELECT * FROM orders WHERE id = ? AND user_id = ? FOR UPDATE', [Number(id) || 0, userId]);
    if (!order) throw notFound('Order not found');
    if (!['new', 'making'].includes(order.status)) throw new AppError(409, 'BAD_STATUS', 'This order is already waiting for you');
    if (order.late_minutes >= 30) throw new AppError(409, 'TOO_LATE', 'We can hold an order for up to 30 minutes');
    await db.run('UPDATE orders SET pickup_at = ?, late_minutes = late_minutes + 10 WHERE id = ?', [new Date(order.pickup_at.getTime() + 600000), order.id]);
  });
  const order = await getOrder(ctx, id);
  announce(ctx, order);
  return order;
}
