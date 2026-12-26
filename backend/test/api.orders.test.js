import { after, beforeEach, test } from 'node:test';
import assert from 'node:assert/strict';
import { createCafe, toLines } from './helpers.js';

let cafe;
beforeEach(async () => {
  await cafe?.close();
  cafe = await createCafe();
});
after(() => cafe.close());

const code = (r) => r.body.error?.code;

test('order ahead from cart to pickup: price, queue, stock, stamps, receipt', async () => {
  await cafe.stock('beans', 1000);
  await cafe.stock('oat', 1000);
  const sara = await cafe.customer();
  const nida = await cafe.barista();
  const placed = await cafe.order(sara, [['Spanish Latte', ['Large', 'Oat', 'Extra shot'], 2], ['Banana Bread']]).expect(201);
  const { order } = placed.body;
  assert.equal(order.lines[0].unit_price, 480 + 60 + 60 + 80);
  assert.equal(order.total, 2 * 680 + 320);
  assert.equal(order.status, 'new');
  assert.equal(order.payment.status, 'pending');
  assert.match(order.code, /^A-\d{3}$/);

  const queue = await nida.get('/staff/queue').expect(200);
  assert.deepEqual(queue.body.orders.map((o) => o.id), [order.id]);
  await nida.post(`/staff/orders/${order.id}/status`, { status: 'ready' }).expect(409); // can't skip a step
  await nida.post(`/staff/orders/${order.id}/status`, { status: 'making' }).expect(200);
  const ready = await nida.post(`/staff/orders/${order.id}/status`, { status: 'ready' }).expect(200);
  assert.equal(ready.body.order.shelf_code, 'B11');
  assert.equal((await sara.get('/me/notifications')).body.notifications[0].type, 'order_ready');
  assert.equal(code(await nida.post(`/staff/orders/${order.id}/status`, { status: 'picked_up' })), 'PAYMENT_REQUIRED');
  await nida.post(`/staff/orders/${order.id}/status`, { status: 'picked_up', payment_method: 'card' }).expect(200);
  await nida.post(`/staff/orders/${order.id}/status`, { status: 'picked_up' }).expect(200); // a retry changes nothing

  // 2 × (18 g × 1.3 + 9 g extra shot) and 2 × 150 ml × 1.3 of oat milk
  assert.equal(await cafe.onHand('beans'), 1000 - 2 * (23 + 9));
  assert.equal(await cafe.onHand('oat'), 1000 - 2 * 195);
  assert.equal((await sara.get('/me/rewards')).body.stamps, 2);
  const history = (await sara.get('/orders?status=past').expect(200)).body;
  assert.equal(history.orders[0].stamps_earned, 2);
  assert.equal(history.has_more, false);

  const token = order.receipt_url.split('/').pop();
  const receipt = await cafe.http.get(`/receipt/${token}`).expect(200);
  assert.match(receipt.text, /Paid by card/);
  assert.match(receipt.text, /Large, Oat, Extra shot/);
  await cafe.http.get(`/track/${token}`).expect(200);
  await cafe.http.get(`/track/${'0'.repeat(32)}`).expect(404);
});

test('sending the same order twice makes one order, even at the same moment', async () => {
  const sara = await cafe.customer();
  const send = () => cafe.order(sara, [['Flat White']], {}, 'same-key');
  const results = await Promise.all([send(), send(), send()]);
  assert.deepEqual(new Set(results.map((r) => r.status)), new Set([201]));
  assert.equal(new Set(results.map((r) => r.body.order.id)).size, 1);
  await sara.post('/orders', { branch_id: cafe.saddar, lines: toLines(cafe.ids, [['Flat White']]) }).expect(422);
});

test('the server rejects made-up options, quantities, items and prices', async () => {
  const sara = await cafe.customer();
  await cafe.order(sara, []).expect(422);
  await cafe.order(sara, [['Flat White', ['Small', 'Large']]]).expect(422);
  await cafe.order(sara, [['Flat White', ['Extra shot', 'Vanilla syrup', 'Less sweet']]]).expect(422);
  await cafe.order(sara, [['Espresso', ['Oat']]]).expect(422);
  await cafe.order(sara, [['Flat White', [], 0]]).expect(422);
  await cafe.order(sara, [['Flat White', [], 1.5]]).expect(422);
  await cafe.order(sara, [['House Blend']]).expect(409); // beans are sold on the website only
  const { body } = await sara.post('/orders', { branch_id: cafe.saddar, total: 1, lines: [{ ...toLines(cafe.ids, [['Flat White']])[0], unit_price: 1 }] }, { 'Idempotency-Key': 'x' }).expect(201);
  assert.equal(body.order.total, 440);
});

test('sold out items, paused ordering and closed branches stop an order', async () => {
  const sara = await cafe.customer();
  const nida = await cafe.barista();
  const item = cafe.ids.items['Matcha Latte'];
  await nida.post(`/staff/items/${item}/sold-out`, { sold_out: true }).expect(200);
  const soldOut = await cafe.order(sara, [['Matcha Latte']]).expect(409);
  assert.deepEqual(soldOut.body.error.fields.item_ids, [item]);
  const menu = await sara.get(`/menu?branch_id=${cafe.saddar}`).expect(200);
  assert.equal(menu.body.items.find((i) => i.id === item).sold_out, true);
  await cafe.order(sara, [['Matcha Latte']], { branch_id: cafe.university }).expect(201); // only sold out at one branch

  await nida.post('/staff/branch/mode', { mode: 'off' }).expect(200);
  assert.equal(code(await cafe.order(sara, [['Flat White']])), 'ORDERING_PAUSED');
  await cafe.counter(nida, [['Flat White']]).expect(201); // the counter keeps working
  await nida.post('/staff/branch/mode', { mode: 'on' }).expect(200);
  cafe.setNow('2026-12-16T18:00:00Z'); // 23:00
  assert.equal(code(await cafe.order(sara, [['Flat White']])), 'BRANCH_CLOSED');
  assert.deepEqual((await sara.get(`/slots?branch_id=${cafe.saddar}`)).body.slots, []);
});

test('busy mode adds ten minutes to the wait', async () => {
  const wait = async () => (await cafe.call().get('/branches')).body.branches[0].wait_minutes;
  const normal = await wait();
  await (await cafe.barista()).post('/staff/branch/mode', { mode: 'busy' }).expect(200);
  assert.equal(await wait(), normal + 10);
});

test('a slot fills up at bar capacity and is refused', async () => {
  const a = await cafe.customer('+923001000001');
  const b = await cafe.customer('+923001000002');
  const { slots } = (await a.get(`/slots?branch_id=${cafe.saddar}`)).body;
  const pickup_at = slots[6].start;
  await cafe.order(a, [['Flat White', [], 8]], { pickup_at }).expect(201); // 640 s of prep, capacity 600
  const after = (await a.get(`/slots?branch_id=${cafe.saddar}`)).body.slots.find((s) => s.start === pickup_at);
  assert.equal(after.full, true);
  assert.equal(code(await cafe.order(b, [['Espresso']], { pickup_at })), 'SLOT_FULL');
  assert.equal(code(await cafe.order(b, [['Espresso']], { pickup_at: '2026-12-16T04:00:00Z' })), 'SLOT_FULL'); // in the past
  assert.equal(code(await cafe.order(b, [['Espresso']], { pickup_at: '2026-12-16T17:00:00Z' })), 'BRANCH_CLOSED'); // after closing
});

test('a customer can hold three unpaid orders and see only their own', async () => {
  const sara = await cafe.customer();
  const other = await cafe.customer('+923001000003');
  let id;
  for (let i = 0; i < 3; i++) id = (await cafe.order(sara, [['Espresso']]).expect(201)).body.order.id;
  assert.equal(code(await cafe.order(sara, [['Espresso']])), 'TOO_MANY_OPEN_ORDERS');
  await other.get(`/orders/${id}`).expect(404);
  await other.post(`/orders/${id}/late`).expect(404);
  await sara.get(`/orders/${id}`).expect(200);
});

test('running late moves pickup back ten minutes, up to thirty', async () => {
  const sara = await cafe.customer();
  const { order } = (await cafe.order(sara, [['Espresso']]).expect(201)).body;
  for (let i = 1; i <= 3; i++) {
    const { body } = await sara.post(`/orders/${order.id}/late`).expect(200);
    assert.equal(new Date(body.order.pickup_at) - new Date(order.pickup_at), i * 600000);
  }
  assert.equal(code(await sara.post(`/orders/${order.id}/late`)), 'TOO_LATE');
});

test('ten stamps become a free drink that works once at checkout', async () => {
  const sara = await cafe.customer();
  const nida = await cafe.barista();
  const { order } = (await cafe.order(sara, [['Espresso', [], 11]]).expect(201)).body;
  await cafe.finish(nida, order.id);
  const { body } = await sara.get('/me/rewards');
  assert.equal(body.stamps, 1);
  assert.equal(body.rewards.length, 1);
  const reward_id = body.rewards[0].id;
  await cafe.order(sara, [['Banana Bread']], { reward_id }).expect(422); // a reward is for a drink
  const free = (await cafe.order(sara, [['Mocha', ['Large']], ['Espresso']], { reward_id }).expect(201)).body.order;
  assert.equal(free.discount, 550); // the dearest drink
  assert.equal(free.total, 280);
  assert.equal(code(await cafe.order(sara, [['Espresso']], { reward_id })), 'REWARD_UNAVAILABLE');
  await nida.post(`/staff/orders/${free.id}/status`, { status: 'cancelled', reason: 'Changed mind' }).expect(200);
  assert.equal((await sara.get('/me/rewards')).body.rewards.length, 1); // it comes back
});

test('an invite gives both friends two stamps after the first paid order', async () => {
  const sara = await cafe.customer();
  const friend = await cafe.customer('+923001000004');
  const invite = (await sara.get('/me/rewards')).body.referral_code;
  await friend.patch('/me', { referral_code: 'NOPE99' }).expect(422);
  await sara.patch('/me', { referral_code: invite }).expect(422);
  await friend.patch('/me', { referral_code: invite.toLowerCase() }).expect(200);
  const nida = await cafe.barista();
  for (let i = 0; i < 2; i++) await cafe.finish(nida, (await cafe.order(friend, [['Espresso']]).expect(201)).body.order.id);
  assert.equal((await friend.get('/me/rewards')).body.stamps, 4);
  assert.equal((await sara.get('/me/rewards')).body.stamps, 2);
});

test('a birthday drink arrives a week before and only once', async () => {
  const sara = await cafe.customer();
  await sara.patch('/me', { birthday: '1995-12-22' }).expect(200);
  await cafe.ctx.jobs.runBirthdays();
  await cafe.ctx.jobs.runBirthdays();
  const { rewards } = (await sara.get('/me/rewards')).body;
  assert.equal(rewards.length, 1);
  assert.equal(rewards[0].type, 'birthday');
  cafe.setNow('2027-01-05T05:00:00Z');
  assert.equal((await sara.get('/me/rewards')).body.rewards.length, 0);
});

test('counter sale with member, tip and a refund that needs a manager', async () => {
  const sara = await cafe.customer();
  const nida = await cafe.barista();
  const { member } = (await nida.get('/staff/members?phone=03001234567').expect(200)).body;
  assert.equal(member.name, 'Sara K.');
  assert.ok(!JSON.stringify(member).includes('3001234567'));
  assert.equal((await nida.get('/staff/members?phone=03009999999')).body.member, null);
  await cafe.counter(nida, [['Flat White']], { payment_method: 'iou' }).expect(422);
  const { order } = (await cafe.counter(nida, [['Flat White', [], 2]], { member_id: member.id, tip_percent: 10, table_label: 'Table 4' }).expect(201)).body;
  assert.equal(order.tip, 88);
  assert.equal(order.total, 968);
  assert.equal(order.channel, 'table');
  assert.equal(order.payment.status, 'paid');
  await cafe.finish(nida, order.id);
  assert.equal((await sara.get('/me/rewards')).body.stamps, 2);

  const refund = (extra) => nida.post(`/staff/orders/${order.id}/status`, { status: 'cancelled', reason: 'Wrong drink', ...extra });
  assert.equal(code(await refund()), 'MANAGER_PIN_REQUIRED');
  assert.equal(code(await refund({ manager_pin: '2222' })), 'MANAGER_PIN_REQUIRED');
  const done = await refund({ manager_pin: '1111' }).expect(200);
  assert.equal(done.body.order.payment.status, 'refunded');
  assert.equal((await sara.get('/me/rewards')).body.stamps, 0);
});

test('staff can’t touch another branch’s orders', async () => {
  const nida = await cafe.barista();
  const omar = await cafe.signIn('+923000000003', '3333');
  const { order } = (await cafe.counter(nida, [['Espresso']]).expect(201)).body;
  await omar.post(`/staff/orders/${order.id}/status`, { status: 'making' }).expect(403);
});

test('an ingredient that runs out sells the item out until a delivery', async () => {
  await cafe.stock('croissant', 2);
  const nida = await cafe.barista();
  const { order } = (await cafe.counter(nida, [['Pistachio Croissant', [], 2]]).expect(201)).body;
  await cafe.finish(nida, order.id);
  assert.equal(await cafe.onHand('croissant'), 0);
  assert.equal(code(await cafe.counter(nida, [['Pistachio Croissant']])), 'SOLD_OUT');
  const owner = await cafe.panel();
  await owner.post('/owner/stock/record', { type: 'delivery', ingredient_id: cafe.ids.ingredients.croissant, qty: 12 }).expect(303);
  await cafe.counter(nida, [['Pistachio Croissant']]).expect(201);
});

test('clock in and out with a PIN', async () => {
  const nida = await cafe.barista();
  assert.equal((await nida.post('/staff/clock', { type: 'in', pin: '2222' }).expect(200)).body.name, 'Nida');
  assert.equal(code(await nida.post('/staff/clock', { type: 'in', pin: '2222' })), 'ALREADY_CLOCKED');
  await nida.post('/staff/clock', { type: 'in', pin: '3333' }).expect(422); // works at the other branch
  await nida.post('/staff/clock', { type: 'out', pin: '2222' }).expect(200);
});

test('closing the day compares cash with sales and can’t run twice', async () => {
  const nida = await cafe.barista();
  const { order } = (await cafe.counter(nida, [['Espresso', [], 2]]).expect(201)).body;
  await nida.post('/staff/day/close', { counted_cash: 560 }).expect(422); // an order is open
  await cafe.finish(nida, order.id);
  const { day } = (await nida.get('/staff/day').expect(200)).body;
  assert.equal(day.cash, 560);
  await nida.post('/staff/day/close', { counted_cash: 'lots' }).expect(422);
  const closed = await nida.post('/staff/day/close', { counted_cash: 550 }).expect(200);
  assert.equal(closed.body.day.is_closed, true);
  await nida.post('/staff/day/close', { counted_cash: 550 }).expect(422);
});

test('beans subscription orders a bag now and every two weeks', async () => {
  const sara = await cafe.customer();
  const body = { item_id: cafe.ids.items['House Blend'], branch_id: cafe.saddar };
  await sara.post('/me/subscriptions', body).expect(201);
  await sara.post('/me/subscriptions', body).expect(422);
  assert.equal((await sara.get('/orders')).body.orders[0].total, 1620);
  cafe.setNow('2026-12-30T06:00:00Z');
  await cafe.ctx.jobs.runBeanSubscriptions();
  await cafe.ctx.jobs.runBeanSubscriptions();
  assert.equal((await sara.get('/orders')).body.orders.length, 2);
  const { subscriptions } = (await sara.get('/me/subscriptions')).body;
  await sara.delete(`/me/subscriptions/${subscriptions[0].id}`).expect(204);
  assert.deepEqual((await sara.get('/me/subscriptions')).body.subscriptions, []);
});
