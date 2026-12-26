import { invalid, notFound } from '../errors.js';
import { WEEKDAYS } from '../domain/time.js';
import { isTime } from './staff.js';

const TEXT = { name: 80, shortName: 40, city: 60, appStoreUrl: 300, playStoreUrl: 300 };
const NUMBERS = ['taxRateBp', 'beansDiscountBp'];

/** Applies saved settings on top of brand.json. */
export async function applySettings(ctx) {
  for (const row of await ctx.db.all('SELECT * FROM settings')) {
    if (row.key in ctx.brand) ctx.brand[row.key] = NUMBERS.includes(row.key) ? Number(row.value) : row.value;
  }
}

/** "17" or "17.5" percent → basis points. */
export function percentToBp(value, label, max = 100) {
  const n = Number(String(value ?? '').trim().replace('%', ''));
  if (String(value ?? '').trim() === '' || !Number.isFinite(n) || n < 0 || n > max) throw invalid(`${label} has to be between 0 and ${max}%`);
  return Math.round(n * 100);
}

export async function saveBrand(ctx, input) {
  const next = {};
  for (const [key, max] of Object.entries(TEXT)) next[key] = String(input[key] ?? '').trim().slice(0, max);
  if (!next.name) throw invalid('Enter the café name');
  if (!next.shortName) next.shortName = next.name.split(' ')[0];
  for (const key of ['appStoreUrl', 'playStoreUrl']) {
    if (next[key] && !/^https:\/\/\S+$/.test(next[key])) throw invalid('App links have to start with https://');
  }
  next.accentColor = String(input.accentColor ?? '').trim();
  if (next.accentColor && !/^#[0-9a-f]{6}$/i.test(next.accentColor)) throw invalid('The accent color looks like #C8742B');
  next.taxRateBp = percentToBp(input.taxRate, 'Tax', 50);
  next.beansDiscountBp = percentToBp(input.beansDiscount, 'The beans discount', 90);
  for (const [key, value] of Object.entries(next)) {
    await ctx.db.run('INSERT INTO settings (`key`, value) VALUES (?, ?) ON DUPLICATE KEY UPDATE value = VALUES(value)', [key, String(value)]);
  }
  await applySettings(ctx);
  ctx.realtime.publish('public', 'menu');
}

export async function saveBranch(ctx, id, input) {
  const area = String(input.area ?? '').trim().slice(0, 80);
  if (!area) throw invalid('Enter the branch name');
  const timezone = String(input.timezone ?? '').trim();
  try {
    new Intl.DateTimeFormat('en', { timeZone: timezone });
  } catch {
    throw invalid('That timezone isn’t known. Use a name like Asia/Karachi.');
  }
  const baristas = Number(input.baristas);
  if (!Number.isFinite(baristas) || baristas < 0.5 || baristas > 20) throw invalid('Baristas at the bar has to be between 0.5 and 20');
  const mapUrl = String(input.map_url ?? '').trim().slice(0, 300);
  if (mapUrl && !/^https:\/\/\S+$/.test(mapUrl)) throw invalid('The map link has to start with https://');
  const hours = WEEKDAYS.map((day, i) => {
    const open = input[`open_${i}`];
    const close = input[`close_${i}`];
    if (!open && !close) return null;
    if (!isTime(open) || !isTime(close)) throw invalid(`Enter both times for ${day}, or clear both to stay closed`);
    return { open, close };
  });
  const values = [
    area, String(input.address ?? '').trim().slice(0, 200), String(input.phone ?? '').trim().slice(0, 30), timezone, mapUrl,
    JSON.stringify(hours), input.is_open ? 1 : 0,
    // One barista gives 300 seconds of work every five minutes.
    Math.round(baristas * 300),
  ];
  if (id) {
    const r = await ctx.db.run(
      'UPDATE branches SET area = ?, address = ?, phone = ?, timezone = ?, map_url = ?, hours_json = ?, is_open = ?, bar_capacity_per_5min = ? WHERE id = ?',
      [...values, id],
    );
    if (r.affectedRows === 0) throw notFound('Branch not found');
  } else {
    await ctx.db.run(
      'INSERT INTO branches (area, address, phone, timezone, map_url, hours_json, is_open, bar_capacity_per_5min) VALUES (?, ?, ?, ?, ?, ?, ?, ?)',
      values,
    );
  }
  ctx.realtime.publish('public', 'branches');
}
