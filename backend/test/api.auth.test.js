import { after, before, test } from 'node:test';
import assert from 'node:assert/strict';
import { createCafe } from './helpers.js';

let cafe;
before(async () => { cafe = await createCafe(); });
after(() => cafe.close());

test('a new customer signs in with a phone code and sets a name', async () => {
  await cafe.call().post('/auth/otp/request', { phone: '0300 555 0001' }).expect(202);
  assert.deepEqual(cafe.sent.at(-1), { channel: 'otp', to: '+923005550001', body: '1234' });
  await cafe.call().post('/auth/otp/verify', { phone: '0300 555 0001', code: '9999' }).expect(422);
  const { body } = await cafe.call().post('/auth/otp/verify', { phone: '+92 300 5550001', code: '1234' }).expect(200);
  assert.equal(body.is_new, true);
  const me = cafe.call(body.token);
  const saved = await me.patch('/me', { name: ' Hamza ', birthday: '1998-05-04' }).expect(200);
  assert.equal(saved.body.user.name, 'Hamza');
  assert.equal(saved.body.user.birthday, '1998-05-04');
  // The code works once.
  await cafe.call().post('/auth/otp/verify', { phone: '+923005550001', code: '1234' }).expect(422);
});

test('bad phones, dates and tokens are refused', async () => {
  await cafe.call().post('/auth/otp/request', { phone: '12' }).expect(422);
  const c = await cafe.signIn('+923005550002');
  await c.patch('/me', { birthday: '2025-02-30' }).expect(422);
  await c.patch('/me', { birthday: '2090-01-01' }).expect(422);
  await c.patch('/me', { name: '  ' }).expect(422);
  await cafe.call().get('/me').expect(401);
  await cafe.call('made-up').get('/branches').expect(401);
  await c.post('/auth/logout').expect(204);
  await c.get('/me').expect(401);
});

test('five codes an hour per phone, and wrong guesses lock the number', async () => {
  for (let i = 0; i < 5; i++) await cafe.call().post('/auth/otp/request', { phone: '+923005550003' }).expect(202);
  const limited = await cafe.call().post('/auth/otp/request', { phone: '+923005550003' }).expect(429);
  assert.equal(limited.body.error.code, 'RATE_LIMITED');
  let last;
  for (let i = 0; i < 12; i++) last = await cafe.call().post('/auth/otp/verify', { phone: '+923005550003', code: '0000' });
  assert.equal(last.status, 429);
});

test('staff sign in with their PIN and get no text message', async () => {
  const before = cafe.sent.length;
  await cafe.call().post('/auth/otp/request', { phone: '+923000000002' }).expect(202);
  assert.equal(cafe.sent.length, before);
  const staff = await cafe.barista();
  assert.equal(staff.user.role, 'staff');
  assert.equal(staff.user.branch_id, cafe.saddar);
  await cafe.call().post('/auth/otp/verify', { phone: '+923000000002', code: '1234' }).expect(422);
});

test('roles are checked on the server', async () => {
  const customer = await cafe.customer('+923005550004');
  const staff = await cafe.barista();
  for (const path of ['/staff/queue', '/staff/day', '/staff/shifts', '/staff/members?phone=1']) {
    await customer.get(path).expect(403);
    await cafe.call().get(path).expect(401);
  }
  await staff.get('/me/rewards').expect(403);
  await staff.get(`/staff/queue?branch_id=${cafe.university}`).expect(403);
  await cafe.call().get('/nothing-here').expect(404);
});

test('deleting an account needs a confirmation and removes personal data', async () => {
  const c = await cafe.customer('+923005550005', 'Gone Soon');
  await c.delete('/me', {}).expect(422);
  const { body } = await cafe.order(c, [['Americano']]).expect(201);
  const blocked = await c.delete('/me', { confirm: true }).expect(409);
  assert.equal(blocked.body.error.code, 'OPEN_ORDER');
  await cafe.finish(await cafe.barista(), body.order.id);
  await c.delete('/me', { confirm: true }).expect(204);
  await c.get('/me').expect(401);
  await cafe.ctx.jobs.runPrivacy();
  const user = await cafe.db.one('SELECT * FROM users WHERE id = ?', [c.user.id]);
  assert.equal(user.phone, null);
  assert.equal(user.name, '');
  assert.equal((await cafe.db.one('SELECT customer_name FROM orders WHERE id = ?', [body.order.id])).customer_name, 'Deleted customer');
  // The number can start over.
  const again = await cafe.signIn('+923005550005');
  assert.notEqual(again.user.id, c.user.id);
});
