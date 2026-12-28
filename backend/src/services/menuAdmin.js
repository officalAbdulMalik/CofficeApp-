// Changes made on the owner panel's Menu & prices and Stock screens.

import { normalizePhone } from './auth.js';
import { invalid, notFound } from '../errors.js';
import { loadIngredients, loadItems, withCosting } from './catalog.js';
import { percentToBp } from './settings.js';
import { refreshSoldOut } from './stock.js';

const KINDS = ['hot', 'iced', 'tea', 'bakery', 'beans'];
const text = (v, max) => String(v ?? '').trim().slice(0, max);
const list = (v) => (v === undefined ? [] : Array.isArray(v) ? v : [v]);

function whole(value, label, { min = 0, max = 100000000 } = {}) {
  const n = Number(String(value ?? '').trim());
  if (String(value ?? '').trim() === '' || !Number.isInteger(n) || n < min || n > max) throw invalid(`${label} has to be a whole number${min > 0 ? ` of ${min} or more` : ''}`);
  return n;
}

/** "4.80" → 480 in a two-decimal currency, "480" → 480 in PKR. */
export function parseMoney(value, digits, label, { allowNegative = false } = {}) {
  const raw = String(value ?? '').trim().replace(/,/g, '');
  const n = Number(raw);
  const minor = Math.round(n * 10 ** digits);
  if (raw === '' || !Number.isFinite(n) || (!allowNegative && n < 0) || Math.abs(minor) > 100000000) throw invalid(`${label} isn’t a valid amount`);
  return minor;
}

export async function saveItem(ctx, id, input) {
  const name = text(input.name, 80);
  if (!name) throw invalid('Enter the item name');
  if (!KINDS.includes(input.kind)) throw invalid('Pick what kind of item it is');
  const category = await ctx.db.one('SELECT id FROM menu_categories WHERE id = ?', [Number(input.category_id) || 0]);
  if (!category) throw invalid('Pick a category');
  const target = percentToBp(input.target_margin, 'Target margin', 95);
  const row = {
    category_id: category.id, name, description: text(input.description, 160), long_description: text(input.long_description, 400), kind: input.kind,
    price: parseMoney(input.price, ctx.currencyDigits, 'Price'), prep_seconds: whole(input.prep_seconds, 'Prep time', { max: 3600 }), target_margin_bp: target,
    is_popular: input.is_popular ? 1 : 0, is_active: input.is_active ? 1 : 0,
    on_app: input.on_app ? 1 : 0, on_web: input.on_web ? 1 : 0, on_counter: input.on_counter ? 1 : 0,
  };
  const groupIds = list(input.groups).map(Number);
  const itemId = await ctx.db.tx(async (db) => {
    let target = id;
    if (id) {
      if (!(await db.one('SELECT id FROM menu_items WHERE id = ?', [id]))) throw notFound('Item not found');
      const columns = Object.keys(row);
      await db.run(`UPDATE menu_items SET ${columns.map((c) => `${c} = ?`).join(', ')} WHERE id = ?`, [...Object.values(row), id]);
    } else {
      const { insertId } = await db.run(`INSERT INTO menu_items (${Object.keys(row).join(', ')}) VALUES (?)`, [Object.values(row)]);
      target = insertId;
    }
    await db.run('DELETE FROM item_modifier_groups WHERE item_id = ?', [target]);
    for (const g of await db.all('SELECT id FROM modifier_groups')) {
      if (groupIds.includes(g.id)) await db.run('INSERT INTO item_modifier_groups (item_id, group_id) VALUES (?, ?)', [target, g.id]);
    }
    return target;
  });
  ctx.realtime.publish('public', 'menu');
  return itemId;
}

/** Replaces an item's recipe from the editor's `ingredient_id[]` and `qty[]` rows. */
export async function saveRecipe(ctx, itemId, input) {
  const ids = list(input.ingredient_id).map(Number);
  const qtys = list(input.qty);
  const lines = new Map();
  ids.forEach((id, i) => {
    if (!id || String(qtys[i] ?? '').trim() === '') return;
    const qty = whole(qtys[i], 'Each recipe amount');
    if (qty > 0) lines.set(id, (lines.get(id) ?? 0) + qty);
  });
  await ctx.db.tx(async (db) => {
    if (!(await db.one('SELECT id FROM menu_items WHERE id = ?', [itemId]))) throw notFound('Item not found');
    const known = await loadIngredients(db);
    await db.run('DELETE FROM recipe_lines WHERE item_id = ?', [itemId]);
    for (const [id, qty] of lines) {
      if (!known.has(id)) throw invalid('Pick an ingredient from the list');
      await db.run('INSERT INTO recipe_lines (item_id, ingredient_id, qty) VALUES (?, ?, ?)', [itemId, id, qty]);
    }
    for (const b of await db.all('SELECT id FROM branches WHERE is_active = 1')) await refreshSoldOut(ctx, db, b.id);
  });
  ctx.realtime.publish('public', 'menu');
}

/** "Set price to suggested". The server works the price out again; the form only names the item. */
export async function applySuggestedPrice(ctx, itemId) {
  const items = withCosting(await loadItems(ctx.db, { includeInactive: true }), await loadIngredients(ctx.db));
  const item = items.find((i) => i.id === itemId);
  if (!item) throw notFound('Item not found');
  if (item.recipe.length === 0) throw invalid('Add a recipe first, so there is a cost to work from');
  await ctx.db.run('UPDATE menu_items SET price = ? WHERE id = ?', [item.suggestedPrice, itemId]);
  ctx.realtime.publish('public', 'menu');
  return item.suggestedPrice;
}

export async function saveCategory(ctx, id, input) {
  const name = text(input.name, 60);
  if (!name) throw invalid('Enter the category name');
  if (id) await ctx.db.run('UPDATE menu_categories SET name = ? WHERE id = ?', [name, id]);
  else {
    const { n } = await ctx.db.one('SELECT COALESCE(MAX(sort), 0) + 1 AS n FROM menu_categories');
    await ctx.db.run('INSERT INTO menu_categories (name, sort) VALUES (?, ?)', [name, n]);
  }
  ctx.realtime.publish('public', 'menu');
}

export async function saveGroup(ctx, id, input) {
  const name = text(input.name, 60);
  if (!name) throw invalid('Enter the option name');
  const role = input.role === 'extras' ? 'extras' : 'primary';
  const max = role === 'extras' ? whole(input.max_choices, 'The limit', { min: 1, max: 20 }) : 1;
  if (id) await ctx.db.run('UPDATE modifier_groups SET name = ?, role = ?, max_choices = ? WHERE id = ?', [name, role, max, id]);
  else {
    const { n } = await ctx.db.one('SELECT COALESCE(MAX(sort), 0) + 1 AS n FROM modifier_groups');
    await ctx.db.run('INSERT INTO modifier_groups (name, role, max_choices, sort) VALUES (?, ?, ?, ?)', [name, role, max, n]);
  }
  ctx.realtime.publish('public', 'menu');
}

export async function saveChoice(ctx, groupId, id, input) {
  const group = await ctx.db.one('SELECT id FROM modifier_groups WHERE id = ?', [groupId]);
  if (!group) throw notFound('Option not found');
  if (id && input.remove) {
    await ctx.db.run('UPDATE modifiers SET is_active = 0 WHERE id = ? AND group_id = ?', [id, groupId]);
  } else {
    const name = text(input.name, 60);
    if (!name) throw invalid('Enter the choice name');
    const delta = parseMoney(input.price_delta || '0', ctx.currencyDigits, 'The price change', { allowNegative: true });
    if (id) await ctx.db.run('UPDATE modifiers SET name = ?, price_delta = ? WHERE id = ? AND group_id = ?', [name, delta, id, groupId]);
    else {
      const { n } = await ctx.db.one('SELECT COALESCE(MAX(sort), 0) + 1 AS n FROM modifiers WHERE group_id = ?', [groupId]);
      await ctx.db.run('INSERT INTO modifiers (group_id, name, price_delta, sort) VALUES (?, ?, ?, ?)', [groupId, name, delta, n]);
    }
  }
  ctx.realtime.publish('public', 'menu');
}

export async function saveSupplier(ctx, id, input) {
  const name = text(input.name, 80);
  if (!name) throw invalid('Enter the supplier name');
  const typed = text(input.whatsapp, 30);
  const whatsapp = typed ? normalizePhone(typed, ctx.config.countryCode) : '';
  if (whatsapp === null) throw invalid('Enter a valid WhatsApp number');
  if (id) await ctx.db.run('UPDATE suppliers SET name = ?, whatsapp = ? WHERE id = ?', [name, whatsapp, id]);
  else await ctx.db.run('INSERT INTO suppliers (name, whatsapp) VALUES (?, ?)', [name, whatsapp]);
}

export async function saveIngredient(ctx, id, input) {
  const name = text(input.name, 80);
  if (!name) throw invalid('Enter the ingredient name');
  if (!['g', 'ml', 'pc'].includes(input.unit)) throw invalid('Pick a unit');
  const cost = parseMoney(input.cost_per_1000, ctx.currencyDigits, 'The cost');
  const supplier = Number(input.supplier_id) || null;
  if (id) await ctx.db.run('UPDATE ingredients SET name = ?, unit = ?, cost_per_1000 = ?, supplier_id = ? WHERE id = ?', [name, input.unit, cost, supplier, id]);
  else await ctx.db.run('INSERT INTO ingredients (name, unit, cost_per_1000, supplier_id) VALUES (?, ?, ?, ?)', [name, input.unit, cost, supplier]);
}
