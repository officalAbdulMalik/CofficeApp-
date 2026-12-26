import { randomUUID } from 'node:crypto';
import request from 'supertest';
import { createApp } from '../src/app.js';
import { normalizeBrand } from '../src/brand.js';
import { createContext } from '../src/context.js';
import { hashSecret } from '../src/domain/crypto.js';
import { insertBase } from '../src/db/base.js';
import { migrate } from '../src/db/migrate.js';
import { createDb } from '../src/db/pool.js';
import { wipe } from '../src/db/seed.js';

const TEST_DB = process.env.TEST_DATABASE_URL ?? 'mysql://brewline:brewline@127.0.0.1:3306/brewline_test';
if (!/test/.test(new URL(TEST_DB).pathname)) throw new Error('TEST_DATABASE_URL must name a test database, because the tests wipe it');

const allDay = Array(7).fill({ open: '07:00', close: '21:00' });
const PASSWORD = 'test-password-1';

/** A fresh café: two branches, the starting menu, an owner, a manager, a barista. */
export async function createCafe({ brand = {}, env = {} } = {}) {
  const db = createDb(TEST_DB);
  await wipe(db);
  await migrate(db);
  const branch = async (area, capacity = 600) =>
    (await db.run('INSERT INTO branches (area, address, phone, timezone, hours_json, bar_capacity_per_5min) VALUES (?, ?, ?, ?, ?, ?)', [area, `1 ${area} Rd`, '+92 21 1', 'Asia/Karachi', JSON.stringify(allDay), capacity])).insertId;
  const saddar = await branch('Saddar');
  const university = await branch('University Rd');
  const ids = await insertBase(db);
  const person = async (role, name, branchId, { phone = null, email = null, pin = null } = {}) =>
    (await db.run('INSERT INTO users (role, name, branch_id, phone, email, pin_hash, password_hash, created_at) VALUES (?, ?, ?, ?, ?, ?, ?, UTC_TIMESTAMP())', [
      role, name, branchId, phone, email, pin && hashSecret(pin), email && hashSecret(PASSWORD),
    ])).insertId;
  const people = {
    owner: await person('owner', 'Olivia', saddar, { email: 'owner@test.cafe' }),
    manager: await person('manager', 'Ali', saddar, { phone: '+923000000001', email: 'manager@test.cafe', pin: '1111' }),
    barista: await person('staff', 'Nida', saddar, { phone: '+923000000002', pin: '2222' }),
    other: await person('staff', 'Omar', university, { phone: '+923000000003', pin: '3333' }),
  };

  // Wednesday 16 December 2026, 10:00 in Karachi.
  let now = new Date('2026-12-16T05:00:00Z');
  const sent = [];
  const messenger = { supports: () => true, send: async (channel, to, body) => { sent.push({ channel, to, body }); } };
  const ctx = await createContext({
    db, clock: () => now, env, messenger,
    brand: normalizeBrand({ name: 'Test Coffee', currency: 'PKR', city: 'Karachi', ...brand }),
    otpSender: { fixedCode: '1234', send: async (phone, code) => { sent.push({ channel: 'otp', to: phone, body: code }); } },
  });
  const http = request(createApp(ctx));

  const call = (token) => {
    const make = (method) => (path, body, headers = {}) => {
      let r = http[method](`/api/v1${path}`).set(headers);
      if (token) r = r.set('Authorization', `Bearer ${token}`);
      return body === undefined ? r : r.send(body);
    };
    return { token, get: make('get'), post: make('post'), patch: make('patch'), delete: make('delete') };
  };
  const signIn = async (phone, code = '1234') => {
    if (code === '1234') await call().post('/auth/otp/request', { phone }).expect(202);
    const { body } = await call().post('/auth/otp/verify', { phone, code }).expect(200);
    return Object.assign(call(body.token), { user: body.user });
  };

  return {
    ctx, db, http, ids, people, sent, call, signIn, saddar, university, password: PASSWORD,
    customer: async (phone = '+923001234567', name = 'Sara Khan') => {
      const c = await signIn(phone);
      await c.patch('/me', { name }).expect(200);
      return c;
    },
    barista: () => signIn('+923000000002', '2222'),
    /** Places a customer order. `lines` are [item name, choice names, qty]. */
    order: (client, lines, extra = {}, key = randomUUID()) =>
      client.post('/orders', { branch_id: saddar, lines: toLines(ids, lines), ...extra }, { 'Idempotency-Key': key }),
    counter: (client, lines, extra = {}, key = randomUUID()) =>
      client.post('/staff/orders', { payment_method: 'cash', lines: toLines(ids, lines), ...extra }, { 'Idempotency-Key': key }),
    /** Moves a ticket all the way to picked up. */
    finish: async (staff, id, method = 'cash') => {
      for (const status of ['making', 'ready']) await staff.post(`/staff/orders/${id}/status`, { status }).expect(200);
      return staff.post(`/staff/orders/${id}/status`, { status: 'picked_up', payment_method: method }).expect(200);
    },
    panel: async (email = 'owner@test.cafe') => {
      const r = await http.post('/owner/login').type('form').send({ email, password: PASSWORD }).expect(303);
      const cookie = r.headers['set-cookie'].map((c) => c.split(';')[0]).join('; ');
      return {
        cookie,
        get: (path) => http.get(path).set('Cookie', cookie),
        post: (path, body = {}) => http.post(path).set('Cookie', cookie).type('form').send(body),
      };
    },
    setNow: (iso) => { now = new Date(iso); },
    later: (minutes) => { now = new Date(now.getTime() + minutes * 60000); },
    stock: async (ingredient, qty, branchId = saddar) =>
      db.run('INSERT INTO stock_levels (branch_id, ingredient_id, qty) VALUES (?, ?, ?) ON DUPLICATE KEY UPDATE qty = VALUES(qty)', [branchId, ids.ingredients[ingredient], qty]),
    onHand: async (ingredient) => (await db.one('SELECT qty FROM stock_levels WHERE branch_id = ? AND ingredient_id = ?', [saddar, ids.ingredients[ingredient]]))?.qty,
    close: () => db.close(),
  };
}

export const toLines = (ids, lines) =>
  lines.map(([name, choices = [], qty = 1]) => ({ item_id: ids.items[name], choice_ids: choices.map((c) => ids.choices[c]), qty }));

/** The message the panel shows after a form post. */
export function flashOf(response) {
  const cookie = (response.headers['set-cookie'] ?? []).find((c) => c.startsWith('brewline_flash='));
  return cookie ? JSON.parse(decodeURIComponent(cookie.split(';')[0].slice('brewline_flash='.length))) : null;
}
