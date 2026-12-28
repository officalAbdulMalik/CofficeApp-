// The menu as the database holds it: categories, items, option groups, recipes.

import { recipeCost, marginBp, marginStatus, suggestedPrice } from '../domain/costing.js';

/** Everything except food and beans is a drink and earns a stamp. */
export const isDrinkKind = (kind) => kind !== 'bakery' && kind !== 'beans';

export async function loadIngredients(db) {
  const rows = await db.all(
    `SELECT i.*, s.name AS supplier_name FROM ingredients i LEFT JOIN suppliers s ON s.id = i.supplier_id ORDER BY i.name`,
  );
  return new Map(
    rows.map((r) => [r.id, { id: r.id, name: r.name, unit: r.unit, costPer1000: r.cost_per_1000, supplierId: r.supplier_id, supplierName: r.supplier_name }]),
  );
}

/** Option groups with their choices, keyed by group id. */
export async function loadGroups(db) {
  const groups = new Map(
    (await db.all('SELECT * FROM modifier_groups ORDER BY sort, id')).map((g) => [
      g.id,
      { id: g.id, name: g.name, role: g.role, maxChoices: g.max_choices, choices: [] },
    ]),
  );
  for (const m of await db.all('SELECT * FROM modifiers WHERE is_active = 1 ORDER BY sort, id')) {
    groups.get(m.group_id)?.choices.push({
      id: m.id,
      groupId: m.group_id,
      role: groups.get(m.group_id).role,
      name: m.name,
      detail: m.detail,
      priceDelta: m.price_delta,
      isDefault: Boolean(m.is_default),
      sizeMultiplierBp: m.size_multiplier_bp,
      ingredientId: m.ingredient_id,
      qty: m.qty,
      replacesIngredientId: m.replaces_ingredient_id,
    });
  }
  return groups;
}

export const loadCategories = (db) => db.all('SELECT id, name, sort FROM menu_categories ORDER BY sort, id');

const CHANNEL_COLUMN = { app: 'on_app', web: 'on_web', counter: 'on_counter', table: 'on_counter' };

/**
 * Items with recipe and option groups.
 * With `branchId`, adds `soldOut` and drops options whose ingredient ran out there.
 */
export async function loadItems(db, { branchId = null, channel = null, includeInactive = false } = {}) {
  const where = [];
  if (!includeInactive) where.push('i.is_active = 1');
  if (channel) where.push(`i.${CHANNEL_COLUMN[channel]} = 1`);
  const rows = await db.all(
    `SELECT i.*, c.name AS category_name, COALESCE(a.sold_out, 0) AS sold_out
     FROM menu_items i
     JOIN menu_categories c ON c.id = i.category_id
     LEFT JOIN branch_item_availability a ON a.item_id = i.id AND a.branch_id = ?
     ${where.length ? `WHERE ${where.join(' AND ')}` : ''}
     ORDER BY c.sort, c.id, i.sort, i.id`,
    [branchId ?? 0],
  );
  const groups = await loadGroups(db);
  const links = await db.all('SELECT item_id, group_id FROM item_modifier_groups');
  const recipes = await db.all('SELECT item_id, ingredient_id, qty FROM recipe_lines');
  const short = branchId
    ? new Map((await db.all('SELECT ingredient_id, qty FROM stock_levels WHERE branch_id = ?', [branchId])).map((r) => [r.ingredient_id, r.qty]))
    : new Map();

  const items = rows.map((r) => ({
    id: r.id,
    categoryId: r.category_id,
    category: r.category_name,
    name: r.name,
    description: r.description,
    longDescription: r.long_description,
    kind: r.kind,
    isDrink: isDrinkKind(r.kind),
    price: r.price,
    prepSeconds: r.prep_seconds,
    targetMarginBp: r.target_margin_bp,
    isPopular: Boolean(r.is_popular),
    isActive: Boolean(r.is_active),
    onApp: Boolean(r.on_app),
    onWeb: Boolean(r.on_web),
    onCounter: Boolean(r.on_counter),
    soldOut: Boolean(r.sold_out),
    recipe: recipes.filter((l) => l.item_id === r.id).map((l) => ({ ingredientId: l.ingredient_id, qty: l.qty })),
    groups: [],
  }));
  for (const item of items) {
    const ids = new Set(links.filter((l) => l.item_id === item.id).map((l) => l.group_id));
    for (const group of groups.values()) {
      if (!ids.has(group.id)) continue;
      const choices = group.choices.filter((c) => {
        if (!c.ingredientId || c.isDefault || !short.has(c.ingredientId)) return true;
        const swapped = item.recipe.find((l) => l.ingredientId === c.replacesIngredientId);
        return short.get(c.ingredientId) >= Math.max(c.qty, swapped?.qty ?? 0, 1);
      });
      if (choices.length > 0) item.groups.push({ ...group, choices });
    }
  }
  return items;
}

/** Adds cost, margin and the suggested price to each item (§6.6). */
export function withCosting(items, ingredients) {
  return items.map((item) => {
    const cost = recipeCost(item.recipe, ingredients);
    const margin = marginBp(item.price, cost);
    return {
      ...item,
      cost,
      marginBp: margin,
      status: item.recipe.length === 0 ? 'none' : marginStatus(margin, item.targetMarginBp),
      suggestedPrice: suggestedPrice(cost, item.targetMarginBp),
      lines: item.recipe.map((l) => {
        const ingredient = ingredients.get(l.ingredientId);
        return { ingredient, qty: l.qty, cost: Math.round((l.qty * ingredient.costPer1000) / 1000) };
      }),
    };
  });
}
