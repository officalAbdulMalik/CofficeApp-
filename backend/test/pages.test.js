import { test } from 'node:test';
import assert from 'node:assert/strict';
import request from 'supertest';
import { createApp } from '../src/app.js';

const brand = {
  name: 'Ember Coffee Co.',
  currency: 'USD',
  taxRateBp: 0,
  features: { rewards: true, coffeePass: true, onlinePayments: false },
  appStoreUrl: '#',
  playStoreUrl: '#',
};
const app = createApp({ brand });

test('website shows live wait, menu with sold out, beans, locations and app links', async () => {
  const res = await request(app).get('/').expect(200);
  assert.match(res.text, /Live wait right now/);
  assert.match(res.text, /Ember Saddar/);
  assert.match(res.text, /19 min/); // University Rd is busy: 9 + 10
  assert.match(res.text, /Spanish Latte/);
  assert.match(res.text, /Sold out/);
  assert.match(res.text, /Coffee Pass/);
  assert.match(res.text, /Beans for home/);
  assert.match(res.text, /Locations &amp; hours/);
  assert.match(res.text, /App Store/);
  assert.match(res.text, /href="\/privacy"/);
  assert.match(res.text, /"@type":"CafeOrCoffeeShop"/);
});

test('website hides Coffee Pass when the brand turns it off', async () => {
  const off = createApp({ brand: { ...brand, features: { ...brand.features, coffeePass: false } } });
  const res = await request(off).get('/').expect(200);
  assert.doesNotMatch(res.text, /id="coffee-pass"/);
});

test('privacy page and 404 render', async () => {
  await request(app).get('/privacy').expect(200);
  const res = await request(app).get('/nope').expect(404);
  assert.match(res.text, /couldn’t find that page/);
});

test('owner Today shows numbers, to-do list, chart and best sellers', async () => {
  const res = await request(app).get('/owner').expect(200);
  assert.equal(res.headers['x-robots-tag'], 'noindex, nofollow');
  for (const text of ['Sales', 'Orders', 'Profit margin', 'To do today', 'Orders by hour', 'Best sellers', 'Close the day']) {
    assert.ok(res.text.includes(text), `missing ${text}`);
  }
  assert.match(res.text, /Almond syrup is out/);
  assert.match(res.text, /margin is below target/);
  assert.match(res.text, /short-staffed/);
});

test('branch selector switches the data', async () => {
  const res = await request(app).get('/owner/stock?branch=2').expect(200);
  assert.match(res.text, /Ember University Rd<\/option>/);
  assert.match(res.text, /value="2" selected/);
});

test('every owner screen renders', async () => {
  for (const path of ['/owner/menu', '/owner/stock', '/owner/staff', '/owner/customers', '/owner/settings', '/owner/close-day']) {
    await request(app).get(path).expect(200);
  }
});

test('menu: set price to suggested uses the server-side price', async () => {
  const before = await request(app).get('/owner/menu?item=1').expect(200);
  assert.match(before.text, /Set price to suggested/);
  const post = await request(app).post('/owner/menu/1/price?branch=1').type('form').send({ price: 1 }).expect(303);
  assert.match(post.headers.location, /item=1&saved=1/);
  const after = await request(app).get(post.headers.location).expect(200);
  assert.match(after.text, /Price updated to \$4\.90/);
  await request(app).post('/owner/menu/999/price').expect(404);
});

test('stock: suggested reorder links to WhatsApp per supplier', async () => {
  const res = await request(app).get('/owner/stock').expect(200);
  assert.match(res.text, /Suggested reorder/);
  assert.match(res.text, /https:\/\/wa\.me\/92300000000\d\?text=/);
});

test('staff: shift grid, gaps, tip pool and training', async () => {
  const res = await request(app).get('/owner/staff').expect(200);
  for (const text of ['Shifts', 'Peak forecast', 'Clock-ins today', 'Tip pool', 'Training']) {
    assert.ok(res.text.includes(text), `missing ${text}`);
  }
});

test('customers: campaign draft needs a message and never sends', async () => {
  const empty = await request(app).post('/owner/customers/campaigns').type('form').send({ segment: 'regulars', channel: 'push' });
  assert.equal(empty.status, 422);
  const ok = await request(app)
    .post('/owner/customers/campaigns')
    .type('form')
    .send({ segment: 'slipping', channel: 'whatsapp', message: 'We miss you', offer: 'Free shot' })
    .expect(200);
  assert.match(ok.text, /Draft ready for 87 customers in Slipping away/);
  assert.match(ok.text, /nothing was sent/);
});
