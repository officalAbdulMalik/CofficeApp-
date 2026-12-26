// The starting menu, recipes, suppliers and options. Both a fresh install and
// the demo use it; the owner edits everything on the panel afterwards.

export const hoursSaddar = [...Array(5).fill({ open: '07:00', close: '21:00' }), { open: '08:00', close: '22:00' }, { open: '08:00', close: '22:00' }];
export const hoursUniversity = [...Array(5).fill({ open: '07:30', close: '21:00' }), { open: '09:00', close: '22:00' }, { open: '09:00', close: '22:00' }];

export const suppliers = {
  roaster: 'Bean There Roasters', dairy: 'Fresh Dairy Co.', pack: 'PackPro Supplies', syrup: 'Sweet Syrups', bakery: 'Morning Bakery',
};

// name, unit, cost per 1000 units, supplier
export const ingredients = {
  beans: ['Espresso beans', 'g', 3900, 'roaster'],
  milk: ['Whole milk', 'ml', 200, 'dairy'],
  skim: ['Skim milk', 'ml', 200, 'dairy'],
  oat: ['Oat milk', 'ml', 400, 'dairy'],
  condensed: ['Condensed milk', 'ml', 1000, 'dairy'],
  cup: ['Cups 12 oz', 'pc', 12000, 'pack'],
  lid: ['Lids', 'pc', 3000, 'pack'],
  vanilla: ['Vanilla syrup', 'ml', 900, 'syrup'],
  caramel: ['Caramel syrup', 'ml', 900, 'syrup'],
  chocolate: ['Chocolate sauce', 'ml', 1200, 'syrup'],
  almond: ['Almond syrup', 'ml', 1100, 'syrup'],
  hazelnut: ['Hazelnut syrup', 'ml', 1000, 'syrup'],
  matcha: ['Matcha powder', 'g', 12500, 'syrup'],
  chai: ['Chai concentrate', 'ml', 500, 'syrup'],
  coldbrew: ['Cold brew concentrate', 'ml', 800, 'roaster'],
  ice: ['Ice', 'g', 60, 'pack'],
  croissant: ['Pistachio croissants', 'pc', 150000, 'bakery'],
  bread: ['Banana bread slices', 'pc', 90000, 'bakery'],
  bagHouse: ['House Blend bags 250 g', 'pc', 1000000, 'roaster'],
  bagGuji: ['Ethiopia Guji bags 250 g', 'pc', 1400000, 'roaster'],
  bagDecaf: ['Decaf bags 250 g', 'pc', 1150000, 'roaster'],
};

export const categories = ['Coffee', 'Iced', 'Tea', 'Bakery', 'Beans'];

export const groups = {
  size: { name: 'Size', role: 'primary', max: 1, choices: [
    { name: 'Small', detail: '8 oz', delta: -40, size: 8000 },
    { name: 'Medium', detail: '12 oz', isDefault: true },
    { name: 'Large', detail: '16 oz', delta: 60, size: 13000 },
  ] },
  milk: { name: 'Milk', role: 'primary', max: 1, choices: [
    { name: 'Whole', isDefault: true },
    { name: 'Oat', delta: 60, ingredient: 'oat', replaces: 'milk' },
    { name: 'Skim', ingredient: 'skim', replaces: 'milk' },
  ] },
  serve: { name: 'Serve', role: 'primary', max: 1, choices: [{ name: 'As is', isDefault: true }, { name: 'Warmed' }] },
  extras: { name: 'Extras', role: 'extras', max: 2, choices: [
    { name: 'Extra shot', delta: 80, ingredient: 'beans', qty: 9 },
    { name: 'Vanilla syrup', delta: 50, ingredient: 'vanilla', qty: 15 },
    { name: 'Caramel syrup', delta: 50, ingredient: 'caramel', qty: 15 },
    { name: 'Less sweet' },
  ] },
};

const cup = { cup: 1, lid: 1 };
const iced = { ...cup, ice: 150 };
const shot = { beans: 18 };
const milky = ['size', 'milk', 'extras'];
const black = ['size', 'extras'];

// category, name, description, price, prep seconds, target margin, kind, option groups, recipe, extra fields
export const items = [
  ['Coffee', 'Spanish Latte', 'Sweet, creamy · most ordered', 480, 90, 7000, 'hot', milky, { ...shot, milk: 150, condensed: 30, ...cup }, { popular: true, long: 'Double espresso with condensed milk. Sweet and creamy.' }],
  ['Coffee', 'Flat White', 'Strong and smooth', 440, 80, 7000, 'hot', milky, { ...shot, milk: 140, ...cup }, { long: 'Double ristretto with a thin layer of silky milk.' }],
  ['Coffee', 'Cappuccino', 'Classic, foamy', 420, 80, 7000, 'hot', milky, { ...shot, milk: 160, ...cup }],
  ['Coffee', 'Americano', 'Espresso and hot water', 340, 50, 7000, 'hot', black, { ...shot, ...cup }],
  ['Coffee', 'Mocha', 'Chocolate and espresso', 490, 100, 7000, 'hot', milky, { ...shot, milk: 150, chocolate: 25, ...cup }],
  ['Coffee', 'Almond Latte', 'Toasted almond, light and nutty', 500, 90, 7000, 'hot', milky, { ...shot, milk: 160, almond: 20, ...cup }],
  ['Coffee', 'Espresso', 'A short, strong double', 280, 40, 6500, 'hot', [], { ...shot, ...cup }],
  ['Coffee', 'Cortado', 'Equal parts espresso and milk', 390, 60, 7000, 'hot', ['milk'], { ...shot, milk: 60, ...cup }],
  ['Coffee', 'Hazelnut Latte', 'Roasted hazelnut, smooth', 490, 90, 7000, 'hot', milky, { ...shot, milk: 160, hazelnut: 20, ...cup }],
  ['Iced', 'Iced Caramel Cold Brew', 'Slow-steeped, caramel cream', 520, 70, 6500, 'iced', milky, { coldbrew: 150, caramel: 15, milk: 60, ...iced }, { popular: true }],
  ['Iced', 'Cold Brew', '18-hour steep, no bitterness', 450, 40, 6500, 'iced', black, { coldbrew: 160, ...iced }],
  ['Iced', 'Iced Latte', 'Espresso over ice and milk', 460, 60, 7000, 'iced', milky, { ...shot, milk: 180, ...iced }],
  ['Tea', 'Matcha Latte', 'Ceremonial matcha, lightly sweet', 480, 80, 7000, 'tea', milky, { matcha: 4, milk: 200, ...cup }],
  ['Tea', 'Chai Latte', 'Spiced black tea and milk', 440, 70, 7000, 'tea', milky, { chai: 120, milk: 120, ...cup }],
  ['Bakery', 'Pistachio Croissant', 'Flaky, pistachio cream', 390, 20, 6000, 'bakery', ['serve'], { croissant: 1 }],
  ['Bakery', 'Banana Bread', 'Moist, walnut top', 320, 20, 6000, 'bakery', ['serve'], { bread: 1 }],
  ['Beans', 'House Blend', 'Chocolate, caramel, toasted nut · 250 g', 1800, 10, 4000, 'beans', [], { bagHouse: 1 }, { webOnly: true }],
  ['Beans', 'Ethiopia Guji', 'Peach, jasmine, black tea · 250 g', 2400, 10, 4000, 'beans', [], { bagGuji: 1 }, { webOnly: true }],
  ['Beans', 'Swiss Water Decaf', 'Cocoa, brown sugar · 250 g', 2000, 10, 4000, 'beans', [], { bagDecaf: 1 }, { webOnly: true }],
];

export const training = ['Espresso dial-in', 'Milk texturing', 'Opening checklist', 'Food safety', 'POS refunds and voids'];

/** Writes the starting catalogue. Returns ids by name. */
export async function insertBase(db) {
  const ids = { suppliers: {}, ingredients: {}, groups: {}, categories: {}, items: {}, choices: {}, training: [] };
  for (const [key, name] of Object.entries(suppliers)) {
    ids.suppliers[key] = (await db.run('INSERT INTO suppliers (name) VALUES (?)', [name])).insertId;
  }
  for (const [key, [name, unit, cost, supplier]] of Object.entries(ingredients)) {
    ids.ingredients[key] = (await db.run('INSERT INTO ingredients (name, unit, cost_per_1000, supplier_id) VALUES (?, ?, ?, ?)', [name, unit, cost, ids.suppliers[supplier]])).insertId;
  }
  let sort = 0;
  for (const [key, g] of Object.entries(groups)) {
    ids.groups[key] = (await db.run('INSERT INTO modifier_groups (name, role, max_choices, sort) VALUES (?, ?, ?, ?)', [g.name, g.role, g.max, ++sort])).insertId;
    for (const [i, c] of g.choices.entries()) {
      const { insertId } = await db.run(
        `INSERT INTO modifiers (group_id, name, detail, price_delta, is_default, size_multiplier_bp, ingredient_id, qty, replaces_ingredient_id, sort)
         VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)`,
        [ids.groups[key], c.name, c.detail ?? '', c.delta ?? 0, c.isDefault ? 1 : 0, c.size ?? 10000, ids.ingredients[c.ingredient] ?? null, c.qty ?? 0, ids.ingredients[c.replaces] ?? null, i + 1],
      );
      ids.choices[c.name] = insertId;
    }
  }
  for (const [i, name] of categories.entries()) {
    ids.categories[name] = (await db.run('INSERT INTO menu_categories (name, sort) VALUES (?, ?)', [name, i + 1])).insertId;
  }
  for (const [i, [category, name, description, price, prep, target, kind, groupKeys, recipe, extra = {}]] of items.entries()) {
    const { insertId } = await db.run(
      `INSERT INTO menu_items (category_id, name, description, long_description, kind, price, prep_seconds, target_margin_bp, is_popular, on_app, sort)
       VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)`,
      [ids.categories[category], name, description, extra.long ?? '', kind, price, prep, target, extra.popular ? 1 : 0, extra.webOnly ? 0 : 1, i + 1],
    );
    ids.items[name] = insertId;
    for (const g of groupKeys) await db.run('INSERT INTO item_modifier_groups (item_id, group_id) VALUES (?, ?)', [insertId, ids.groups[g]]);
    for (const [key, qty] of Object.entries(recipe)) await db.run('INSERT INTO recipe_lines (item_id, ingredient_id, qty) VALUES (?, ?, ?)', [insertId, ids.ingredients[key], qty]);
  }
  for (const name of training) ids.training.push((await db.run('INSERT INTO training_tasks (name) VALUES (?)', [name])).insertId);
  return ids;
}
