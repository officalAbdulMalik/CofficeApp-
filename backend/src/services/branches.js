import { notFound, invalid } from '../errors.js';
import { hoursSummary, openWindow } from '../domain/time.js';
import { asapPickup, listSlots, slotLoads, waitMinutes } from '../domain/slots.js';

const parse = (value) => (typeof value === 'string' ? JSON.parse(value) : value);

/** Orders older than this no longer count as work waiting at the bar. */
const STALE_MS = 2 * 60 * 60 * 1000;

/** Prep work booked at a branch: what is waiting now, and per pickup slot. */
export async function barLoad(db, branchId, now) {
  const rows = await db.all(
    `SELECT o.status, o.pickup_at, SUM(oi.prep_seconds * oi.qty) AS prep
     FROM orders o JOIN order_items oi ON oi.order_id = o.id
     WHERE o.branch_id = ? AND o.status IN ('new','making','ready') AND o.pickup_at > ?
     GROUP BY o.id`,
    [branchId, new Date(now.getTime() - STALE_MS)],
  );
  const soon = now.getTime() + 15 * 60 * 1000;
  return {
    // Orders booked for later don't hold up someone ordering now.
    backlogSeconds: rows
      .filter((r) => r.status !== 'ready' && r.pickup_at.getTime() <= soon)
      .reduce((sum, r) => sum + Number(r.prep), 0),
    loads: slotLoads(rows.map((r) => ({ pickupAt: r.pickup_at, prepSeconds: Number(r.prep) }))),
  };
}

export async function branchView(ctx, row, db = ctx.db) {
  const now = ctx.now();
  const hours = parse(row.hours_json);
  const window = openWindow(hours, now, row.timezone);
  const { backlogSeconds, loads } = await barLoad(db, row.id, now);
  return {
    id: row.id,
    name: ctx.brand.shortName,
    area: row.area,
    address: row.address,
    phone: row.phone,
    timezone: row.timezone,
    mapUrl: row.map_url || `https://www.google.com/maps/search/?api=1&query=${encodeURIComponent(`${row.address || row.area}`)}`,
    hours,
    hoursSummary: hoursSummary(hours),
    isManuallyOpen: Boolean(row.is_open),
    isOpen: Boolean(row.is_open) && window !== null,
    closesAt: window?.to ?? null,
    capacity: row.bar_capacity_per_5min,
    orderingMode: row.app_ordering_mode,
    isActive: Boolean(row.is_active),
    waitMinutes: waitMinutes({ backlogSeconds, capacity: row.bar_capacity_per_5min, mode: row.app_ordering_mode }),
    loads,
  };
}

export async function listBranches(ctx, { includeInactive = false } = {}) {
  const rows = await ctx.db.all(`SELECT * FROM branches ${includeInactive ? '' : 'WHERE is_active = 1'} ORDER BY id`);
  return Promise.all(rows.map((row) => branchView(ctx, row)));
}

export async function getBranch(ctx, id, { db = ctx.db, lock = false } = {}) {
  const row = await db.one(`SELECT * FROM branches WHERE id = ? AND is_active = 1${lock ? ' FOR UPDATE' : ''}`, [Number(id) || 0]);
  if (!row) throw notFound('Branch not found');
  return branchView(ctx, row, db);
}

/** Earliest instant a new app order could be ready. */
export const earliestPickup = (branch, now) => new Date(now.getTime() + branch.waitMinutes * 60000);

export function asapFor(branch, now) {
  return asapPickup({ earliest: earliestPickup(branch, now), loads: branch.loads, capacity: branch.capacity });
}

export function slotsFor(branch, now) {
  if (!branch.isOpen) return [];
  return listSlots({ earliest: earliestPickup(branch, now), closesAt: branch.closesAt, loads: branch.loads, capacity: branch.capacity });
}

export async function setOrderingMode(ctx, branchId, mode) {
  if (!['on', 'busy', 'off'].includes(mode)) throw invalid('Pick On, Busy or Off', { mode: ['Unknown mode'] });
  await getBranch(ctx, branchId);
  await ctx.db.run('UPDATE branches SET app_ordering_mode = ? WHERE id = ?', [mode, branchId]);
  ctx.realtime.publish('public', 'branches');
}
