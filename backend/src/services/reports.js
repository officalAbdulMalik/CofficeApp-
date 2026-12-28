import { invalid } from '../errors.js';
import { addDays, dayBounds, openWindow, zoned } from '../domain/time.js';
import { changeBp } from '../domain/money.js';
import { loadIngredients, loadItems, withCosting } from './catalog.js';
import { stockView } from './stock.js';
import { staffView } from './staff.js';

async function salesBetween(db, branchId, from, to) {
  const row = await db.one(
    `SELECT COUNT(*) AS orders, COALESCE(SUM(total - tip), 0) AS sales, COALESCE(SUM(subtotal - discount), 0) AS net,
       COALESCE(SUM(tax), 0) AS tax, COALESCE(SUM(tip), 0) AS tips
     FROM orders WHERE branch_id = ? AND status <> 'cancelled' AND created_at >= ? AND created_at < ?`,
    [branchId, from, to],
  );
  const cost = await db.one(
    `SELECT COALESCE(SUM(i.unit_cost * i.qty), 0) AS n FROM order_items i JOIN orders o ON o.id = i.order_id
     WHERE o.branch_id = ? AND o.status <> 'cancelled' AND o.created_at >= ? AND o.created_at < ?`,
    [branchId, from, to],
  );
  const net = Number(row.net);
  return {
    orders: row.orders, sales: Number(row.sales), tax: Number(row.tax), tips: Number(row.tips),
    marginBp: net > 0 ? Math.round(((net - Number(cost.n)) / net) * 10000) : 0,
  };
}

async function ordersPerHour(db, branch, date) {
  const { from, to } = dayBounds(date, branch.timezone);
  const counts = new Array(24).fill(0);
  for (const r of await db.all("SELECT created_at FROM orders WHERE branch_id = ? AND status <> 'cancelled' AND created_at >= ? AND created_at < ?", [branch.id, from, to])) {
    counts[zoned(r.created_at, branch.timezone).hour] += 1;
  }
  return counts;
}

/** Sales, orders and margin so far today, against the same weekday last week up to this time. */
export async function todayView(ctx, branch) {
  const now = ctx.now();
  const today = zoned(now, branch.timezone).date;
  const lastWeek = addDays(today, -7);
  const { from } = dayBounds(today, branch.timezone);
  const before = dayBounds(lastWeek, branch.timezone).from;
  const until = new Date(before.getTime() + (now - from));
  const [current, previous] = await Promise.all([
    salesBetween(ctx.db, branch.id, from, new Date(now.getTime() + 1000)),
    salesBetween(ctx.db, branch.id, before, until),
  ]);

  const [todayHours, lastHours] = await Promise.all([ordersPerHour(ctx.db, branch, today), ordersPerHour(ctx.db, branch, lastWeek)]);
  const busy = todayHours.map((n, h) => (n + lastHours[h] > 0 ? h : null)).filter((h) => h !== null);
  const window = branch.hours[zoned(now, branch.timezone).weekday];
  const first = Math.min(...busy, window ? Number(window.open.slice(0, 2)) : 8);
  const last = Math.max(...busy, window && window.close > window.open ? Number(window.close.slice(0, 2)) - 1 : 20);
  const hours = [];
  for (let h = first; h <= last; h++) hours.push({ hour: h, orders: todayHours[h], lastWeek: lastHours[h] });

  const sellers = await ctx.db.all(
    `SELECT i.item_id, MAX(i.name) AS name, SUM(i.qty) AS cups, SUM((i.unit_price - i.unit_cost) * i.qty) AS profit
     FROM order_items i JOIN orders o ON o.id = i.order_id
     WHERE o.branch_id = ? AND o.status <> 'cancelled' AND o.created_at >= ? GROUP BY i.item_id ORDER BY cups DESC, profit DESC LIMIT 5`,
    [branch.id, from],
  );
  return {
    date: today,
    stats: [
      { label: 'Sales', value: current.sales, money: true, changeBp: previous.sales ? changeBp(current.sales, previous.sales) : null },
      { label: 'Orders', value: current.orders, changeBp: previous.orders ? changeBp(current.orders, previous.orders) : null },
      { label: 'Profit margin', valueBp: current.marginBp, points: true, changeBp: previous.orders && current.orders ? current.marginBp - previous.marginBp : null },
    ],
    todos: await todoList(ctx, branch),
    hours,
    peak: Math.max(1, ...hours.map((h) => Math.max(h.orders, h.lastWeek))),
    sellers: sellers.map((s) => ({ name: s.name, cups: Number(s.cups), profitPerCup: Math.round(Number(s.profit) / Number(s.cups)) })),
  };
}

/** "To do today" (§6.8): low stock, margins below target, thin shifts and customer messages. */
export async function todoList(ctx, branch) {
  const todos = [];
  const q = `branch=${branch.id}`;
  const stock = await stockView(ctx, branch);
  for (const row of stock.rows.filter((r) => r.status === 'out' || r.status === 'low')) {
    todos.push({
      kind: 'stock',
      title: row.status === 'out' ? `${row.ingredient.name} is out` : `${row.ingredient.name} runs out in ${row.runsOut}`,
      detail: row.status === 'out' ? 'Items that need it are sold out.' : 'At this week’s pace.',
      action: 'Reorder', href: `/owner/stock?${q}`,
    });
  }
  const menu = withCosting(await loadItems(ctx.db), await loadIngredients(ctx.db));
  for (const item of menu.filter((m) => m.status === 'below')) {
    todos.push({
      kind: 'margin', title: `${item.name} margin is below target`,
      detail: `${(item.marginBp / 100).toFixed(1)}% against a ${item.targetMarginBp / 100}% target.`,
      action: 'Fix price', href: `/owner/menu?${q}&item=${item.id}`,
    });
  }
  for (const day of (await staffView(ctx, branch)).days.filter((d) => d.gap)) {
    todos.push({
      kind: 'staff', title: day.peakCover === 0 ? `Nobody is on ${day.day}` : `${day.day} is short-staffed`,
      detail: day.forecast ? `${day.forecast} orders an hour expected, ${day.peakCover} on at peak.` : 'No shifts planned yet.',
      action: 'Plan shifts', href: `/owner/staff?${q}`,
    });
  }
  const open = await ctx.db.one(
    "SELECT COUNT(*) AS n FROM support_messages m LEFT JOIN orders o ON o.id = m.order_id WHERE m.status = 'open' AND (o.branch_id = ? OR o.id IS NULL)",
    [branch.id],
  );
  if (open.n > 0) {
    todos.push({ kind: 'message', title: `${open.n} customer message${open.n === 1 ? '' : 's'} to answer`, detail: 'Sent from the app or website.', action: 'Read', href: `/owner/customers?${q}#messages` });
  }
  return todos;
}

/** Totals and expected cash for one local day. */
export async function dayReport(ctx, branch, date) {
  const { from, to } = dayBounds(date, branch.timezone);
  const totals = await salesBetween(ctx.db, branch.id, from, to);
  const methods = await ctx.db.all(
    `SELECT p.method, COUNT(*) AS orders, SUM(p.amount) AS amount FROM payments p JOIN orders o ON o.id = p.order_id
     WHERE o.branch_id = ? AND p.status = 'paid' AND p.paid_at >= ? AND p.paid_at < ? GROUP BY p.method`,
    [branch.id, from, to],
  );
  const refunds = await ctx.db.one(
    "SELECT COALESCE(SUM(p.amount), 0) AS n FROM payments p JOIN orders o ON o.id = p.order_id WHERE o.branch_id = ? AND p.status = 'refunded' AND o.status_changed_at >= ? AND o.status_changed_at < ?",
    [branch.id, from, to],
  );
  const open = await ctx.db.one("SELECT COUNT(*) AS n FROM orders WHERE branch_id = ? AND status IN ('new','making','ready')", [branch.id]);
  // Cash given back today for a sale taken on an earlier day comes out of today's drawer.
  const olderCash = await ctx.db.one(
    `SELECT COALESCE(SUM(p.amount), 0) AS n FROM payments p JOIN orders o ON o.id = p.order_id
     WHERE o.branch_id = ? AND p.status = 'refunded' AND p.method = 'cash' AND p.paid_at < ? AND o.status_changed_at >= ? AND o.status_changed_at < ?`,
    [branch.id, from, from, to],
  );
  const by = (m) => Number(methods.find((x) => x.method === m)?.amount ?? 0);
  return {
    date, ...totals, cash: Math.max(0, by('cash') - Number(olderCash.n)), card: by('card'), qr: by('qr'), refunds: Number(refunds.n), openOrders: open.n,
    closed: await ctx.db.one('SELECT d.*, u.name AS closed_by_name FROM day_closes d JOIN users u ON u.id = d.closed_by WHERE d.branch_id = ? AND d.close_date = ?', [branch.id, date]),
  };
}

/** The local day being closed: after midnight during a late shift it's still "yesterday". */
export function businessDate(ctx, branch) {
  const window = openWindow(branch.hours, ctx.now(), branch.timezone);
  return zoned(window?.from ?? ctx.now(), branch.timezone).date;
}

export async function closeDay(ctx, branch, user, { countedCash, note }) {
  if (!Number.isInteger(countedCash) || countedCash < 0) throw invalid('Enter the cash in the drawer');
  const date = businessDate(ctx, branch);
  const report = await dayReport(ctx, branch, date);
  if (report.closed) throw invalid('This day is already closed');
  if (report.openOrders > 0) throw invalid(`Finish or cancel the ${report.openOrders} open order${report.openOrders === 1 ? '' : 's'} first`);
  const { closed: _closed, ...saved } = report;
  await ctx.db.run(
    'INSERT INTO day_closes (branch_id, close_date, expected_cash, counted_cash, note, report_json, closed_by, created_at) VALUES (?, ?, ?, ?, ?, ?, ?, ?)',
    [branch.id, date, report.cash, countedCash, String(note ?? '').trim().slice(0, 400), JSON.stringify(saved), user.id, ctx.now()],
  );
}
