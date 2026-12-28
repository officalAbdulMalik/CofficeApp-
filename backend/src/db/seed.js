// Demo data: Ember Coffee Co. with two branches, staff, customers and five
// weeks of orders, so every screen has something to show. Never for a real café.
// Usage: npm run seed            (empty database)
//        npm run seed -- --reset (wipes the database first)

import { hashSecret, inviteCode, randomHex } from '../domain/crypto.js';
import { orderTotals, priceItem } from '../domain/pricing.js';
import { addDays, dayBounds, openWindow, toInstant, weekdayOf, weekStart, zoned } from '../domain/time.js';
import { loadIngredients, loadItems } from '../services/catalog.js';
import { hoursSaddar, hoursUniversity, insertBase } from './base.js';
import { migrate } from './migrate.js';
import { createDb } from './pool.js';

export const DEMO = {
  ownerEmail: 'owner@ember.test', managerEmail: 'ali@ember.test', password: 'ember-demo-1',
  sara: '+923001234567', nida: '+923000000000', nidaPin: '1234', managerPin: '1111',
};
const TZ = 'Asia/Karachi';

/** Small seeded random generator, so the demo looks the same every time. */
function random(seed) {
  let a = seed;
  return () => {
    a = (a + 0x6d2b79f5) | 0;
    let t = Math.imul(a ^ (a >>> 15), 1 | a);
    t = (t + Math.imul(t ^ (t >>> 7), 61 | t)) ^ t;
    return ((t ^ (t >>> 14)) >>> 0) / 4294967296;
  };
}

const HOUR_WEIGHTS = { 7: 5, 8: 14, 9: 16, 10: 10, 11: 8, 12: 7, 13: 9, 14: 8, 15: 6, 16: 8, 17: 9, 18: 6, 19: 4, 20: 2 };
const ITEM_WEIGHTS = {
  'Spanish Latte': 20, 'Flat White': 11, Cappuccino: 10, 'Iced Caramel Cold Brew': 12, 'Matcha Latte': 8, 'Iced Latte': 8, Americano: 7,
  Mocha: 4, Cortado: 3, 'Hazelnut Latte': 4, 'Cold Brew': 4, 'Chai Latte': 4, Espresso: 2, 'Pistachio Croissant': 7, 'Banana Bread': 5, 'House Blend': 1,
};
const NAMES = ['Hamza Malik', 'Ayesha Siddiqui', 'Bilal Sheikh', 'Fatima Noor', 'Danish Iqbal', 'Maryam Javed', 'Omar Farooq', 'Hira Baig', 'Saad Qureshi', 'Zainab Ali',
  'Usama Tariq', 'Noor Fatima', 'Ahmed Raza', 'Mahnoor Khan', 'Taha Hussain', 'Iqra Aslam', 'Faizan Butt', 'Laiba Shah', 'Shahzaib Mirza', 'Rabia Anwar',
  'Kamran Akhtar', 'Sana Yousaf', 'Talha Mehmood', 'Aliza Haider', 'Waleed Zafar', 'Komal Rafiq'];

export async function seedDemo(db, { now = new Date(), days = 35, perDay = [62, 40] } = {}) {
  if (await db.one('SELECT id FROM users LIMIT 1')) throw new Error('The database already has data. Use --reset to wipe it first.');
  now = new Date(Math.floor(now.getTime() / 1000) * 1000);
  const rand = random(20261211);
  const pick = (weights) => {
    const entries = Object.entries(weights);
    let r = rand() * entries.reduce((s, [, w]) => s + w, 0);
    for (const [key, w] of entries) if ((r -= w) <= 0) return key;
    return entries.at(-1)[0];
  };
  const today = zoned(now, TZ).date;

  const branch = async (area, address, phone, hours, capacity, mode) =>
    (await db.run('INSERT INTO branches (area, address, phone, timezone, hours_json, bar_capacity_per_5min, app_ordering_mode, last_order_number) VALUES (?, ?, ?, ?, ?, ?, ?, 216)', [area, address, phone, TZ, JSON.stringify(hours), capacity, mode])).insertId;
  const saddar = await branch('Saddar', '14 Abdullah Haroon Rd, Saddar, Karachi', '+92 21 0000001', hoursSaddar, 600, 'on');
  const university = await branch('University Rd', '221 University Rd, Gulshan-e-Iqbal, Karachi', '+92 21 0000002', hoursUniversity, 450, 'busy');
  const ids = await insertBase(db);
  for (const [i, id] of Object.values(ids.suppliers).entries()) await db.run('UPDATE suppliers SET whatsapp = ? WHERE id = ?', [`+92 300 000000${i + 1}`, id]);

  const password = hashSecret(DEMO.password);
  const person = async (role, name, branchId, { phone = null, email = null, pin = null } = {}) =>
    (await db.run('INSERT INTO users (role, name, branch_id, phone, email, pin_hash, password_hash, created_at) VALUES (?, ?, ?, ?, ?, ?, ?, ?)', [
      role, name, branchId, phone, email, pin && hashSecret(pin), email && password, dayBounds(addDays(today, -200), TZ).from,
    ])).insertId;
  await person('owner', 'Ember Owner', saddar, { email: DEMO.ownerEmail });
  const ali = await person('manager', 'Ali Raza', saddar, { phone: '+923000000001', email: DEMO.managerEmail, pin: DEMO.managerPin });
  const nida = await person('staff', 'Nida Khan', saddar, { phone: DEMO.nida, pin: DEMO.nidaPin });
  const bilal = await person('staff', 'Bilal Ahmed', saddar, { phone: '+923000000002', pin: '2222' });
  const zara = await person('staff', 'Zara Siddiqui', saddar, { phone: '+923000000003', pin: '3333' });
  const hina = await person('manager', 'Hina Aziz', university, { phone: '+923000000004', email: 'hina@ember.test', pin: '4444' });
  const omar = await person('staff', 'Omar Latif', university, { phone: '+923000000005', pin: '5555' });
  const usama = await person('staff', 'Usama Khalid', university, { phone: '+923000000006', pin: '6666' });
  for (const [task, who] of [[0, [ali, nida, bilal]], [1, [ali, nida, bilal, zara]], [2, [ali, nida]], [3, [ali, nida, zara]], [4, [ali]]]) {
    for (const id of who) await db.run('INSERT INTO training_done (task_id, user_id) VALUES (?, ?)', [ids.training[task], id]);
  }

  // Shifts for last, this and next week.
  const weekPlan = {
    [saddar]: { [ali]: ['07:00-15:00', 5], [nida]: ['07:00-15:00', 7, [2]], [bilal]: ['13:00-21:00', 7, [3]], [zara]: ['13:00-21:00', 7, [0, 4]] },
    [university]: { [hina]: ['07:30-15:30', 5], [omar]: ['08:00-16:00', 7, [1]], [usama]: ['13:00-21:00', 7, [2]] },
  };
  for (const [branchId, people] of Object.entries(weekPlan)) {
    for (const [userId, [hours, count, off = []]] of Object.entries(people)) {
      const [starts, ends] = hours.split('-');
      for (let d = -7; d < 14; d++) {
        const date = addDays(weekStart(today), d);
        const weekday = weekdayOf(date);
        if (weekday >= count || off.includes(weekday)) continue;
        const lateStart = weekday >= 5 && starts < '09:00' ? '09:00' : starts;
        await db.run('INSERT INTO shifts (branch_id, user_id, work_date, starts, ends, is_published) VALUES (?, ?, ?, ?, ?, ?)', [branchId, userId, date, lateStart, ends, d < 7 ? 1 : 0]);
        for (const [type, time] of [['in', lateStart], ['out', ends]]) {
          const at = toInstant(date, time, TZ);
          if (at <= now) await db.run('INSERT INTO clock_events (user_id, branch_id, type, at) VALUES (?, ?, ?, ?)', [userId, branchId, type, at]);
        }
      }
    }
  }

  // Customers: Sara and Usman from the design, then regulars, new faces and a few who stopped coming.
  const customers = [];
  const addCustomer = async (name, phone, extra = {}) => {
    const { insertId } = await db.run('INSERT INTO users (role, name, phone, birthday, referral_code, created_at) VALUES (?, ?, ?, ?, ?, ?)', [
      'customer', name, phone, extra.birthday ?? null, extra.code ?? inviteCode(), dayBounds(addDays(today, -90), TZ).from,
    ]);
    customers.push({ id: insertId, name, drinks: 0, from: 0, to: days, weight: 1, ...extra });
    return insertId;
  };
  const birthdayIn = (n, year) => `${year}${addDays(today, n).slice(4)}`.replace('-02-29', '-02-28');
  await addCustomer('Sara Khan', DEMO.sara, { birthday: birthdayIn(5, 1998), code: 'SARA42', weight: 0, stamps: 7 });
  await addCustomer('Usman Karim', '+923004561812', { weight: 3, stamps: 9 });
  for (const [i, name] of NAMES.entries()) {
    const kind = i < 12 ? { weight: 4 } : i < 18 ? { weight: 2, to: days - 24 } : { weight: 2, from: Math.max(0, days - Number(today.slice(8)) + 1) };
    await addCustomer(name, `+9230090000${String(i + 10)}`, { ...kind, birthday: i % 3 === 0 ? birthdayIn(i * 9 + 3, 1990 + (i % 12)) : null });
  }

  const items = new Map((await loadItems(db)).map((i) => [i.name, i]));
  const ingredientMap = await loadIngredients(db);
  const rows = [];
  const itemRows = [];
  const paymentRows = [];
  const usage = new Map();
  let orderId = 0;

  const addOrder = ({ branchId, at, status = 'picked_up', customer = null, channel, picks, tip = 0, changedAt, shelf = null, name, method, table = null }) => {
    orderId += 1;
    const lines = picks.map(([itemName, choiceNames, qty]) => {
      const item = items.get(itemName);
      const wanted = item.groups.flatMap((g) => g.choices.filter((c) => choiceNames.includes(c.name)).map((c) => c.id));
      return { item, qty, isDrink: item.isDrink, ...priceItem(item, wanted, ingredientMap) };
    });
    const totals = orderTotals(lines, { tipPercent: tip });
    const done = status === 'picked_up';
    const counter = channel === 'counter' || channel === 'table';
    const pickup = new Date(at.getTime() + (counter ? 4 : 9) * 60000);
    const prefix = { app: 'A', web: 'W', counter: 'C', table: 'T' }[channel];
    rows.push([orderId, `${prefix}-${String((orderId % 999) + 1).padStart(3, '0')}`, randomHex(16), branchId, customer?.id ?? null, customer?.name ?? name ?? 'Walk-in', channel, table, status,
      pickup, shelf, totals.subtotal, 0, 0, totals.tip, totals.total, done ? 1 : 0, at, changedAt ?? (done ? pickup : at), done ? pickup : null]);
    for (const l of lines) {
      itemRows.push([orderId, l.item.id, l.item.name, l.qty, l.unitPrice, l.unitCost, l.item.prepSeconds, l.isDrink ? 1 : 0,
        JSON.stringify({ choices: l.choices.map((c) => ({ id: c.id, name: c.name, role: c.role })), usage: l.usage })]);
      if (customer && done && l.isDrink) customer.drinks += l.qty;
      if (done) {
        const key = `${branchId}|${zoned(at, TZ).date}`;
        if (!usage.has(key)) usage.set(key, new Map());
        for (const u of l.usage) usage.get(key).set(u.ingredientId, (usage.get(key).get(u.ingredientId) ?? 0) + u.qty * l.qty);
      }
    }
    const paid = done || counter;
    paymentRows.push([orderId, paid ? method ?? pick({ cash: 5, card: 4, qr: 3 }) : null, paid ? 'paid' : 'pending', totals.total, paid ? (counter ? at : pickup) : null]);
  };

  const choicesFor = (itemName) => {
    const names = [];
    if (['hot', 'iced', 'tea'].includes(items.get(itemName).kind)) {
      names.push(pick({ Small: 2, Medium: 6, Large: 3 }), pick({ Whole: 6, Oat: 3, Skim: 1 }));
      if (rand() < 0.15) names.push(pick({ 'Extra shot': 3, 'Vanilla syrup': 2, 'Caramel syrup': 2 }));
    }
    return names;
  };

  for (let d = 0; d <= days; d++) {
    const date = addDays(today, d - days);
    for (const [index, branchId] of [saddar, university].entries()) {
      const weekend = weekdayOf(date) >= 5 ? 1.25 : 1;
      const count = Math.round(perDay[index] * weekend * (0.85 + rand() * 0.3) * (0.92 + (d / days) * 0.12));
      for (let n = 0; n < count; n++) {
        const at = toInstant(date, `${String(pick(HOUR_WEIGHTS)).padStart(2, '0')}:${String(Math.floor(rand() * 60)).padStart(2, '0')}`, TZ);
        // Today stops half an hour ago; the live tickets below take over.
        if (at.getTime() > now.getTime() - 30 * 60000) continue;
        const known = rand() < 0.35 ? customers.filter((c) => c.weight > 0 && d >= c.from && d <= c.to) : [];
        const customer = known.length ? known[Number(pick(Object.fromEntries(known.map((c, i) => [i, c.weight]))))] : null;
        const picks = [];
        const lineCount = rand() < 0.7 ? 1 : 2;
        for (let l = 0; l < lineCount; l++) {
          const itemName = pick(ITEM_WEIGHTS);
          picks.push([itemName, choicesFor(itemName), rand() < 0.12 ? 2 : 1]);
        }
        const channel = customer ? pick({ app: 6, web: 2, counter: 2 }) : pick({ counter: 8, table: 2 });
        addOrder({ branchId, at, customer, channel, picks, tip: channel === 'counter' ? Number(pick({ 0: 7, 5: 2, 10: 1 })) : 0, table: channel === 'table' ? `Table ${1 + Math.floor(rand() * 8)}` : null });
      }
    }
  }

  // Sara's own history, as in the design.
  const sara = customers[0];
  for (const [daysAgo, time, picks] of [
    [13, '17:30', [['Cappuccino', [], 2], ['Mocha', [], 1]]], [11, '09:12', [['Spanish Latte', [], 1], ['Banana Bread', [], 1]]],
    [4, '08:20', [['Iced Caramel Cold Brew', [], 1]]], [1, '08:46', [['Flat White', ['Large', 'Oat', 'Extra shot'], 1]]],
  ]) addOrder({ branchId: saddar, at: toInstant(addDays(today, -daysAgo), time, TZ), customer: sara, channel: 'app', picks });

  // A live queue, when the café is open right now.
  if (openWindow(hoursSaddar, now, TZ)) {
    const ago = (m) => new Date(now.getTime() - m * 60000);
    const by = (n) => customers.find((c) => c.name.startsWith(n));
    addOrder({ branchId: saddar, at: ago(12), changedAt: ago(2), status: 'ready', shelf: 'B11', customer: by('Bilal'), channel: 'app', picks: [['Mocha', ['Large'], 1]] });
    addOrder({ branchId: saddar, at: ago(9), changedAt: ago(5), status: 'making', channel: 'table', table: 'Table 5', name: 'Table 5', picks: [['Flat White', ['Small'], 2], ['Matcha Latte', ['Oat'], 1]] });
    addOrder({ branchId: saddar, at: ago(2), status: 'new', channel: 'counter', picks: [['Cappuccino', [], 2]] });
    addOrder({ branchId: saddar, at: ago(1), status: 'new', customer: by('Hamza'), channel: 'app', picks: [['Iced Caramel Cold Brew', ['Large', 'Oat'], 1], ['Americano', [], 1]] });
  }

  const bulk = async (sql, values) => {
    for (let i = 0; i < values.length; i += 500) await db.run(sql, [values.slice(i, i + 500)]);
  };
  await bulk(`INSERT INTO orders (id, code, public_token, branch_id, user_id, customer_name, channel, table_label, status, pickup_at, shelf_code, subtotal, discount, tax, tip, total,
    is_stock_taken, created_at, status_changed_at, picked_up_at) VALUES ?`, rows);
  await bulk('INSERT INTO order_items (order_id, item_id, name, qty, unit_price, unit_cost, prep_seconds, is_drink, modifiers_json) VALUES ?', itemRows);
  await bulk('INSERT INTO payments (order_id, method, status, amount, paid_at) VALUES ?', paymentRows);
  const stamps = customers.map((c) => [c.id, c.stamps ?? c.drinks % 10]).filter(([, n]) => n > 0);
  await bulk('INSERT INTO stamp_ledger (user_id, delta, reason, created_at) VALUES ?', stamps.map(([id, n]) => [id, n, 'order', now]));

  // One usage line per ingredient per day, then what is on the shelves now.
  const movements = [];
  const pace = new Map();
  for (const [key, used] of usage) {
    const [branchId, date] = key.split('|');
    for (const [ingredientId, qty] of used) {
      movements.push([Number(branchId), ingredientId, -qty, 'sale', 'Daily total', dayBounds(date, TZ).from]);
      const k = `${branchId}|${ingredientId}`;
      pace.set(k, (pace.get(k) ?? 0) + qty / (days + 1));
    }
  }
  await bulk('INSERT INTO stock_movements (branch_id, ingredient_id, delta, reason, ref, created_at) VALUES ?', movements);
  // Days of stock left; anything not listed has plenty.
  const daysLeft = { [saddar]: { oat: 0.12, cup: 1.4, croissant: 0.8 }, [university]: { milk: 1, croissant: 0.5 } };
  const levels = [];
  for (const branchId of [saddar, university]) {
    for (const [key, ingredientId] of Object.entries(ids.ingredients)) {
      const perDayQty = pace.get(`${branchId}|${ingredientId}`) ?? { g: 300, ml: 300, pc: 2 }[ingredientMap.get(ingredientId).unit];
      const left = key === 'almond' ? 0 : Math.ceil(perDayQty * (daysLeft[branchId][key] ?? 5));
      levels.push([branchId, ingredientId, left, Math.ceil(perDayQty * 2)]);
    }
  }
  await bulk('INSERT INTO stock_levels (branch_id, ingredient_id, qty, par_level) VALUES ?', levels);
  for (const branchId of [saddar, university]) {
    await db.run("INSERT INTO branch_item_availability (branch_id, item_id, sold_out, reason) VALUES (?, ?, 1, 'stock')", [branchId, ids.items['Almond Latte']]);
  }
  return { orders: rows.length, customers: customers.length };
}

/** Drops every table. Only the demo and the tests use this. */
export async function wipe(db) {
  const tables = await db.all('SELECT table_name AS name FROM information_schema.tables WHERE table_schema = DATABASE()');
  if (tables.length === 0) return;
  await db.tx(async (tx) => {
    await tx.run('SET FOREIGN_KEY_CHECKS = 0');
    await tx.run(`DROP TABLE ${tables.map((t) => `\`${t.name}\``).join(', ')}`);
    await tx.run('SET FOREIGN_KEY_CHECKS = 1');
  });
}

if (import.meta.filename === process.argv[1]) {
  if (process.env.NODE_ENV === 'production') {
    console.error('Demo data is not for production. Use "npm run setup" for a real café.');
    process.exit(1);
  }
  const db = createDb();
  try {
    if (process.argv.includes('--reset')) await wipe(db);
    await migrate(db);
    const { orders, customers } = await seedDemo(db);
    console.log(`Demo ready: ${orders} orders, ${customers} customers.`);
    console.log(`Owner panel  ${DEMO.ownerEmail} / ${DEMO.password}`);
    console.log(`App customer 300 1234567, code 1234 · barista 300 0000000, PIN ${DEMO.nidaPin} · manager PIN ${DEMO.managerPin}`);
  } catch (error) {
    console.error(error.message);
    process.exitCode = 1;
  } finally {
    await db.close();
  }
}
