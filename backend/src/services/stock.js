import { invalid, notFound } from '../errors.js';
import { openHours, dayBounds, zoned, addDays } from '../domain/time.js';
import { hoursLeft, stockStatus, suggestedReorder, runsOutLabel, whatsAppOrderLink } from '../domain/stock.js';
import { loadIngredients } from './catalog.js';

/** Applies one change to a branch's stock and records why. */
export async function moveStock(ctx, db, { branchId, ingredientId, delta, reason, ref = null, userId = null }) {
  if (delta === 0 && reason !== 'count') return;
  if (reason === 'sale') {
    // An ingredient nobody has counted yet isn't tracked, so a sale can't sell it out.
    await db.run('UPDATE stock_levels SET qty = GREATEST(0, qty + ?) WHERE branch_id = ? AND ingredient_id = ?', [delta, branchId, ingredientId]);
  } else {
    await db.run(
      `INSERT INTO stock_levels (branch_id, ingredient_id, qty) VALUES (?, ?, ?)
       ON DUPLICATE KEY UPDATE qty = GREATEST(0, qty + ?)`,
      [branchId, ingredientId, Math.max(0, delta), delta],
    );
  }
  await db.run(
    'INSERT INTO stock_movements (branch_id, ingredient_id, delta, reason, ref, user_id, created_at) VALUES (?, ?, ?, ?, ?, ?, ?)',
    [branchId, ingredientId, delta, reason, ref, userId, ctx.now()],
  );
}

/** Takes an order's ingredients out of stock, once (§6.5). */
export async function takeOrderStock(ctx, db, order, items, userId) {
  if (order.is_stock_taken) return;
  const totals = new Map();
  for (const item of items) {
    for (const u of item.modifiers.usage) totals.set(u.ingredientId, (totals.get(u.ingredientId) ?? 0) + u.qty * item.qty);
  }
  // Fixed order, so two orders finishing together can't deadlock.
  for (const [ingredientId, qty] of [...totals].sort((a, b) => a[0] - b[0])) {
    await moveStock(ctx, db, { branchId: order.branch_id, ingredientId, delta: -qty, reason: 'sale', ref: order.code, userId });
  }
  await db.run('UPDATE orders SET is_stock_taken = 1 WHERE id = ?', [order.id]);
  await refreshSoldOut(ctx, db, order.branch_id);
}

/**
 * Marks items sold out when an ingredient can't make one more, and brings them
 * back after a delivery. Items staff marked by hand are left alone.
 */
export async function refreshSoldOut(ctx, db, branchId) {
  const short = await db.all(
    `SELECT DISTINCT r.item_id FROM recipe_lines r
     JOIN stock_levels s ON s.ingredient_id = r.ingredient_id AND s.branch_id = ?
     WHERE s.qty < r.qty`,
    [branchId],
  );
  const shortIds = new Set(short.map((r) => r.item_id));
  const rows = await db.all('SELECT * FROM branch_item_availability WHERE branch_id = ? AND sold_out = 1', [branchId]);
  const out = new Map(rows.map((r) => [r.item_id, r.reason]));
  let changed = false;
  for (const id of shortIds) {
    if (out.has(id)) continue;
    await setSoldOutRow(db, branchId, id, true, 'stock');
    changed = true;
  }
  for (const [id, reason] of out) {
    if (reason !== 'stock' || shortIds.has(id)) continue;
    await setSoldOutRow(db, branchId, id, false, 'stock');
    changed = true;
  }
  if (changed) ctx.realtime.publish('public', 'menu');
}

const setSoldOutRow = (db, branchId, itemId, soldOut, reason) =>
  db.run(
    `INSERT INTO branch_item_availability (branch_id, item_id, sold_out, reason) VALUES (?, ?, ?, ?)
     ON DUPLICATE KEY UPDATE sold_out = VALUES(sold_out), reason = VALUES(reason)`,
    [branchId, itemId, soldOut ? 1 : 0, reason],
  );

/** Staff marking an item sold out, or back in stock. */
export async function setSoldOut(ctx, branchId, itemId, soldOut) {
  const item = await ctx.db.one('SELECT id FROM menu_items WHERE id = ?', [itemId]);
  if (!item) throw notFound('Item not found');
  await setSoldOutRow(ctx.db, branchId, itemId, soldOut, 'manual');
  ctx.realtime.publish('public', 'menu');
}

/** Stock table rows and the suggested reorder for one branch. */
export async function stockView(ctx, branch) {
  const ingredients = await loadIngredients(ctx.db);
  const suppliers = new Map((await ctx.db.all('SELECT * FROM suppliers ORDER BY name')).map((s) => [s.id, s]));
  const today = zoned(ctx.now(), branch.timezone);
  const open = openHours(branch.hours[today.weekday]) || 14;

  // Pace: average sale per day over the last 7 full days, or since the first sale.
  const from = dayBounds(addDays(today.date, -7), branch.timezone).from;
  const used = await ctx.db.all(
    `SELECT ingredient_id, -SUM(delta) AS qty, MIN(created_at) AS first_at FROM stock_movements
     WHERE branch_id = ? AND reason = 'sale' AND created_at >= ? GROUP BY ingredient_id`,
    [branch.id, from],
  );
  const levels = await ctx.db.all('SELECT * FROM stock_levels WHERE branch_id = ?', [branch.id]);
  const onHand = new Map(levels.map((l) => [l.ingredient_id, l]));
  const pace = new Map(
    used.map((u) => {
      const days = Math.max(1, Math.ceil((ctx.now() - u.first_at) / 86400000));
      return [u.ingredient_id, Math.round(Number(u.qty) / Math.min(8, days))];
    }),
  );
  const rows = [...ingredients.values()].map((ingredient) => {
    const level = {
      ingredient,
      onHand: onHand.get(ingredient.id)?.qty ?? 0,
      parLevel: onHand.get(ingredient.id)?.par_level ?? 0,
      usesPerDay: pace.get(ingredient.id) ?? 0,
    };
    const hours = hoursLeft(level.onHand, level.usesPerDay, open);
    if (!onHand.has(ingredient.id)) return { ...level, hours: Infinity, runsOut: '—', status: 'untracked' };
    return {
      ...level,
      hours,
      runsOut: level.onHand <= 0 ? 'Now' : runsOutLabel(hours, open),
      status: stockStatus(level, open),
    };
  });
  const rank = { out: 0, low: 1, reorder: 2, untracked: 3, ok: 4 };
  rows.sort((a, b) => rank[a.status] - rank[b.status] || a.hours - b.hours || a.ingredient.name.localeCompare(b.ingredient.name));

  const pending = await ctx.db.all(
    `SELECT p.*, s.name AS supplier_name FROM purchase_orders p JOIN suppliers s ON s.id = p.supplier_id
     WHERE p.branch_id = ? AND p.status = 'sent' ORDER BY p.created_at DESC`,
    [branch.id],
  );
  const ordered = new Set(pending.flatMap((p) => json(p.lines_json).map((l) => l.ingredientId)));
  const reorder = suggestedReorder(
    rows.filter((r) => r.status !== 'untracked' && r.ingredient.supplierId && !ordered.has(r.ingredient.id)),
    suppliers,
    open,
  );
  const movements = await ctx.db.all(
    `SELECT m.*, i.name, i.unit, u.name AS user_name FROM stock_movements m JOIN ingredients i ON i.id = m.ingredient_id
     LEFT JOIN users u ON u.id = m.user_id
     WHERE m.branch_id = ? AND m.reason <> 'sale' ORDER BY m.id DESC LIMIT 12`,
    [branch.id],
  );
  return { rows, reorder, movements, pending: pending.map((p) => ({ ...p, lines: json(p.lines_json) })), suppliers: [...suppliers.values()] };
}

const json = (v) => (typeof v === 'string' ? JSON.parse(v) : v);

/** Records a supplier order and returns the WhatsApp link with its text. */
export async function sendPurchaseOrder(ctx, branch, supplierId) {
  const { reorder } = await stockView(ctx, branch);
  const group = reorder.find((g) => g.supplier.id === Number(supplierId));
  if (!group) throw invalid('There is nothing to order from that supplier now');
  if (!group.supplier.whatsapp) throw invalid(`Add a WhatsApp number for ${group.supplier.name} first`);
  const lines = group.lines.map((l) => ({
    ingredientId: l.ingredient.id, name: l.ingredient.name, unit: l.ingredient.unit, qty: l.qty,
    cost: Math.round((l.qty * l.ingredient.costPer1000) / 1000),
  }));
  await ctx.db.run(
    'INSERT INTO purchase_orders (supplier_id, branch_id, lines_json, total, created_at) VALUES (?, ?, ?, ?, ?)',
    [group.supplier.id, branch.id, JSON.stringify(lines), lines.reduce((s, l) => s + l.cost, 0), ctx.now()],
  );
  return whatsAppOrderLink(group.supplier.whatsapp, `${ctx.brand.name}, ${branch.area}`, group.lines);
}

export async function receivePurchaseOrder(ctx, branch, id, userId) {
  await ctx.db.tx(async (db) => {
    const po = await db.one("SELECT * FROM purchase_orders WHERE id = ? AND branch_id = ? AND status = 'sent' FOR UPDATE", [id, branch.id]);
    if (!po) throw notFound('That order was already received or cancelled');
    for (const l of json(po.lines_json)) {
      await moveStock(ctx, db, { branchId: branch.id, ingredientId: l.ingredientId, delta: l.qty, reason: 'delivery', ref: `PO ${po.id}`, userId });
    }
    await db.run("UPDATE purchase_orders SET status = 'received', received_at = ? WHERE id = ?", [ctx.now(), po.id]);
    await refreshSoldOut(ctx, db, branch.id);
  });
}

export async function cancelPurchaseOrder(ctx, branch, id) {
  await ctx.db.run("UPDATE purchase_orders SET status = 'cancelled' WHERE id = ? AND branch_id = ? AND status = 'sent'", [id, branch.id]);
}

/** Delivery, waste or count for one ingredient. */
export async function recordStock(ctx, branch, { ingredientId, type, qty, note, userId }) {
  if (!['delivery', 'waste', 'count'].includes(type)) throw invalid('Pick delivery, waste or count');
  if (!Number.isInteger(qty) || qty < 0 || qty > 100000000 || (qty === 0 && type !== 'count')) throw invalid('Enter an amount above zero');
  await ctx.db.tx(async (db) => {
    const ingredient = await db.one('SELECT id FROM ingredients WHERE id = ?', [ingredientId]);
    if (!ingredient) throw notFound('Ingredient not found');
    const level = await db.one('SELECT qty FROM stock_levels WHERE branch_id = ? AND ingredient_id = ? FOR UPDATE', [branch.id, ingredientId]);
    const current = level?.qty ?? 0;
    const delta = type === 'count' ? qty - current : type === 'waste' ? -Math.min(qty, current) : qty;
    await moveStock(ctx, db, { branchId: branch.id, ingredientId, delta, reason: type, ref: note || null, userId });
    await refreshSoldOut(ctx, db, branch.id);
  });
}

export async function setParLevel(ctx, branch, ingredientId, parLevel) {
  if (!Number.isInteger(parLevel) || parLevel < 0) throw invalid('Enter a par level of zero or more');
  await ctx.db.run(
    'INSERT INTO stock_levels (branch_id, ingredient_id, par_level) VALUES (?, ?, ?) ON DUPLICATE KEY UPDATE par_level = VALUES(par_level)',
    [branch.id, ingredientId, parLevel],
  );
}
