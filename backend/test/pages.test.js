import { after, before, test } from 'node:test';
import assert from 'node:assert/strict';
import { createCafe, flashOf } from './helpers.js';

let cafe;
let owner;
before(async () => {
  cafe = await createCafe({ brand: { name: 'Ember <Coffee>' } });
  owner = await cafe.panel();
});
after(() => cafe.close());

const flash = async (request) => flashOf(await request.expect(303));

test('website shows the menu, branches and beans, with safe headers', async () => {
  const r = await cafe.http.get('/').expect(200);
  for (const text of ['Spanish Latte', 'Rs', '480', 'Saddar', 'House Blend', 'Live wait right now']) assert.ok(r.text.includes(text), text);
  assert.ok(!r.text.includes('Ember <Coffee>'));
  assert.match(r.headers['content-security-policy'], /script-src 'self'/);
  await cafe.http.get('/account').expect(200);
  await cafe.http.get('/privacy').expect(200);
  await cafe.http.get('/no-such-page').expect(404);
});

test('the owner panel needs a sign-in', async () => {
  for (const path of ['/owner', '/owner/menu', '/owner/settings']) {
    assert.equal((await cafe.http.get(path).expect(303)).headers.location, '/owner/login');
  }
  await cafe.http.post('/owner/menu/items').type('form').send({ name: 'X' }).expect(303).expect('Location', '/owner/login');
  const wrong = await cafe.http.post('/owner/login').type('form').send({ email: 'owner@test.cafe', password: 'nope' }).expect(401);
  assert.match(wrong.text, /don’t match/);
  await cafe.http.get('/owner').set('Cookie', 'brewline_panel=%E0%A4%A').expect(303);
});

test('every panel page opens for the owner on both branches', async () => {
  for (const path of ['', '/orders', '/close-day', '/menu', '/menu?item=new', '/menu/options', '/stock', '/stock/supplies', '/staff', '/staff?week=garbage', '/customers', '/settings', '/orders?date=2026-99-99']) {
    for (const branch of [cafe.saddar, cafe.university]) {
      const r = await owner.get(`/owner${path}${path.includes('?') ? '&' : '?'}branch=${branch}`);
      assert.equal(r.status, 200, `${path}: ${r.text.slice(0, 300)}`);
      assert.equal(r.headers['x-robots-tag'], 'noindex, nofollow');
      assert.ok(!r.text.includes('undefined'), `${path} shows "undefined"`);
      assert.ok(!r.text.includes('NaN'), `${path} shows "NaN"`);
    }
  }
});

test('a manager sees one branch and no settings', async () => {
  const manager = await cafe.panel('manager@test.cafe');
  const page = await manager.get(`/owner?branch=${cafe.university}`).expect(200);
  assert.ok(!page.text.includes('University Rd'));
  assert.ok(!page.text.includes('/owner/settings'));
  await manager.get('/owner/settings').expect(403);
  await manager.post('/owner/settings/brand', { name: 'Mine', taxRate: 0, beansDiscount: 0 }).expect(403);
});

test('forms from another site are refused', async () => {
  await owner.post('/owner/mode', { mode: 'off' }).set('Origin', 'https://evil.example').expect(403);
});

test('adding an item, its recipe and the suggested price reaches the app menu', async () => {
  const form = { name: 'Cardamom Latte', price: '300', target_margin: '70', category_id: cafe.ids.categories.Coffee, kind: 'hot', prep_seconds: 80, groups: [cafe.ids.groups.size, cafe.ids.groups.milk], on_app: 1, on_web: 1, is_active: 1 };
  const added = await owner.post('/owner/menu/items', form).expect(303);
  assert.equal(flashOf(added).kind, 'good');
  const id = Number(new URL(added.headers.location, 'http://x').searchParams.get('item'));
  const find = async () => (await cafe.call().get(`/menu?branch_id=${cafe.saddar}`)).body.items.find((i) => i.id === id);
  assert.deepEqual((await find()).groups.map((g) => g.name), ['Size', 'Milk']);
  await owner.post(`/owner/menu/items/${id}/recipe`, { ingredient_id: [cafe.ids.ingredients.beans, cafe.ids.ingredients.milk, ''], qty: ['18', '200', ''] }).expect(303);
  assert.match((await owner.get(`/owner/menu?item=${id}`)).text, /Set price to suggested/);
  await owner.post(`/owner/menu/items/${id}/price`).expect(303);
  assert.ok((await find()).price > 300);
  assert.equal((await flash(owner.post(`/owner/menu/items/${id}`, { ...form, price: 'free' }))).kind, 'bad');
  await owner.post(`/owner/menu/items/${id}`, { ...form, is_active: '' }).expect(303);
  assert.equal(await find(), undefined);
});

test('options and categories can be added, changed and removed', async () => {
  const size = cafe.ids.groups.size;
  assert.equal((await flash(owner.post(`/owner/menu/groups/${size}/choices`, { name: 'Huge', price_delta: '120' }))).kind, 'good');
  const huge = await cafe.db.one("SELECT * FROM modifiers WHERE name = 'Huge'");
  assert.equal(huge.price_delta, 120);
  await owner.post(`/owner/menu/groups/${size}/choices/${huge.id}`, { name: 'Huge', price_delta: '-10' }).expect(303);
  assert.equal((await cafe.db.one('SELECT price_delta FROM modifiers WHERE id = ?', [huge.id])).price_delta, -10);
  await owner.post(`/owner/menu/groups/${size}/choices/${huge.id}`, { name: 'Huge', price_delta: '0', remove: '1' }).expect(303);
  const menu = (await cafe.call().get(`/menu?branch_id=${cafe.saddar}`)).body;
  assert.ok(!JSON.stringify(menu).includes('Huge'));
  assert.equal((await flash(owner.post('/owner/menu/categories', { name: 'Seasonal' }))).kind, 'good');
  assert.equal((await flash(owner.post('/owner/menu/groups', { name: 'Sweetness', role: 'primary', max_choices: 1 }))).kind, 'good');
});

test('stock: count, waste, supplier order on WhatsApp and receiving it', async () => {
  const beans = cafe.ids.ingredients.beans;
  await owner.post('/owner/stock/record', { type: 'count', ingredient_id: beans, qty: 500 }).expect(303);
  await owner.post('/owner/stock/record', { type: 'waste', ingredient_id: beans, qty: 100 }).expect(303);
  assert.equal(await cafe.onHand('beans'), 400);
  assert.equal((await flash(owner.post('/owner/stock/record', { type: 'waste', ingredient_id: beans, qty: '' }))).kind, 'bad');
  await owner.post(`/owner/stock/ingredients/${beans}`, { name: 'Espresso beans', unit: 'g', cost_per_1000: '3900', supplier_id: cafe.ids.suppliers.roaster, par_level: '5000' }).expect(303);
  assert.equal((await flash(owner.post(`/owner/stock/order/${cafe.ids.suppliers.roaster}`))).kind, 'bad'); // no number yet
  await owner.post(`/owner/stock/suppliers/${cafe.ids.suppliers.roaster}`, { name: 'Bean There', whatsapp: '0300 1112223' }).expect(303);
  const sent = await owner.post(`/owner/stock/order/${cafe.ids.suppliers.roaster}`).expect(303);
  assert.match(sent.headers.location, /^https:\/\/wa\.me\/923001112223\?text=/);
  const po = await cafe.db.one('SELECT id FROM purchase_orders');
  await owner.post(`/owner/stock/purchase/${po.id}/receive`).expect(303);
  assert.ok((await cafe.onHand('beans')) >= 5000);
  const again = await cafe.onHand('beans');
  await owner.post(`/owner/stock/purchase/${po.id}/receive`).expect(303);
  assert.equal(await cafe.onHand('beans'), again);
});

test('shifts are drafted, published and shown to staff', async () => {
  const shift = { user_id: cafe.people.barista, date: '2026-12-17', week: '2026-12-14', starts: '07:00', ends: '15:00' };
  await owner.post('/owner/staff/shifts', shift).expect(303);
  const nida = await cafe.barista();
  assert.deepEqual((await nida.get('/staff/shifts')).body.shifts, []);
  await owner.post('/owner/staff/publish', { week: '2026-12-14' }).expect(303);
  assert.equal((await nida.get('/staff/shifts')).body.shifts.length, 1);
  cafe.setNow('2026-12-17T09:59:00Z');
  assert.equal((await nida.get('/staff/shifts')).body.shifts.length, 1);
  // 15:00 in Karachi: the shift is over, so it is no longer a next one.
  cafe.setNow('2026-12-17T10:00:00Z');
  assert.deepEqual((await nida.get('/staff/shifts')).body.shifts, []);
  cafe.setNow('2026-12-16T05:00:00Z');
  assert.equal((await flash(owner.post('/owner/staff/shifts', { ...shift, ends: '06:00' }))).kind, 'bad');
  await owner.post('/owner/staff/shifts', { ...shift, clear: '1' }).expect(303);
  assert.deepEqual((await nida.get('/staff/shifts')).body.shifts, []);
});

test('a campaign reaches the app inbox with its offer, and messages get answered', async () => {
  const sara = await cafe.customer();
  assert.equal((await owner.post('/owner/customers/campaigns', { segment: 'all', channel: 'push', message: '', offer: 'none' })).status, 422);
  const sent = await flash(owner.post('/owner/customers/campaigns', { segment: 'all', channel: 'push', message: 'Free <b>cookie</b>', offer: 'stamps_2' }));
  assert.equal(sent.kind, 'good');
  const inbox = (await sara.get('/me/notifications')).body.notifications;
  assert.ok(inbox.some((n) => n.body.includes('cookie') || n.title.includes('cookie')), JSON.stringify(inbox));
  assert.equal((await sara.get('/me/rewards')).body.stamps, 2);
  await sara.post('/me/support', { message: 'My cup leaked' }).expect(201);
  const page = await owner.get('/owner/customers').expect(200);
  assert.match(page.text, /My cup leaked/);
  assert.ok(!page.text.includes('<b>cookie</b>'));
  const { id } = await cafe.db.one('SELECT id FROM support_messages');
  await owner.post(`/owner/customers/messages/${id}/done`).expect(303);
  assert.match((await owner.get('/owner/customers')).text, /Answered/);
});

test('settings change the brand, tax, branches, accounts and password', async () => {
  const brand = { name: 'New Name', shortName: 'New', city: 'Lahore', taxRate: '13', beansDiscount: '15', accentColor: '#112233', appStoreUrl: '', playStoreUrl: 'https://play.google.com/x' };
  assert.equal((await flash(owner.post('/owner/settings/brand', { ...brand, accentColor: 'red;}' }))).kind, 'bad');
  assert.equal((await flash(owner.post('/owner/settings/brand', { ...brand, appStoreUrl: 'javascript:alert(1)' }))).kind, 'bad');
  await owner.post('/owner/settings/brand', brand).expect(303);
  const home = await cafe.http.get('/');
  assert.match(home.text, /New Name/);
  assert.match(home.text, /play\.google\.com/);
  const sara = await cafe.customer('+923001000009');
  assert.equal((await cafe.order(sara, [['Americano']]).expect(201)).body.order.tax, 44);

  const hours = Object.fromEntries([...Array(7).keys()].flatMap((i) => [[`open_${i}`, '08:00'], [`close_${i}`, '18:00']]));
  const branch = { area: 'Clifton', address: '1 Sea View', phone: '', map_url: '', timezone: 'Asia/Karachi', baristas: '2', is_open: '1', ...hours };
  assert.equal((await flash(owner.post('/owner/settings/branches', { ...branch, timezone: 'Mars/Base' }))).kind, 'bad');
  await owner.post('/owner/settings/branches', branch).expect(303);
  assert.ok((await cafe.call().get('/branches')).body.branches.some((b) => b.area === 'Clifton' && b.is_open));

  const account = { name: 'Zara', role: 'staff', branch_id: cafe.saddar, phone: '0300 7778889', pin: '7788', email: '', password: '' };
  assert.equal((await flash(owner.post('/owner/settings/accounts', { ...account, pin: '2222' }))).kind, 'bad'); // Nida's PIN
  assert.equal((await flash(owner.post('/owner/settings/accounts', account))).kind, 'good');
  const zara = await cafe.signIn('+923007778889', '7788');
  await owner.post(`/owner/settings/accounts/${zara.user.id}/remove`).expect(303);
  await zara.get('/me').expect(401);
  assert.equal((await flash(owner.post(`/owner/settings/accounts/${cafe.people.owner}/remove`))).kind, 'bad');

  assert.equal((await flash(owner.post('/owner/settings/password', { current: 'wrong', next: 'another-one-9' }))).kind, 'bad');
});

test('cancelling from the panel and signing out', async () => {
  const nida = await cafe.barista();
  const { order } = (await cafe.counter(nida, [['Espresso']]).expect(201)).body;
  const done = await flash(owner.post(`/owner/orders/${order.id}/cancel`, { reason: 'Spilled', date: '2026-12-16' }));
  assert.match(done.text, /money back/);
  await owner.post('/owner/logout').expect(303);
  await owner.get('/owner').expect(303);
});
