import { after, before, test } from 'node:test';
import assert from 'node:assert/strict';
import { createServer } from 'node:http';
import { once } from 'node:events';
import WebSocket from 'ws';
import { createCafe } from './helpers.js';

let cafe;
let server;
let sockets;
before(async () => {
  cafe = await createCafe();
  server = createServer();
  sockets = cafe.ctx.realtime.attach(server, cafe.ctx);
  server.listen(0);
  await once(server, 'listening');
});
after(async () => {
  for (const c of sockets.clients) c.terminate();
  sockets.close();
  server.close();
  await cafe.close();
});

async function listen(hello) {
  const socket = new WebSocket(`ws://127.0.0.1:${server.address().port}/api/v1/realtime`);
  const heard = [];
  await once(socket, 'open');
  socket.send(JSON.stringify(hello));
  await once(socket, 'message'); // connected
  socket.on('message', (m) => heard.push(JSON.parse(m).changed));
  return heard;
}

test('the bar, the customer and the tracking page hear about an order; strangers don’t', async () => {
  const sara = await cafe.customer();
  const nida = await cafe.barista();
  const omar = await cafe.signIn('+923000000003', '3333');
  const bar = await listen({ token: nida.token });
  const phone = await listen({ token: sara.token });
  // Asking for another branch doesn't work for staff.
  const otherBranch = await listen({ token: omar.token, branch_id: cafe.saddar });
  const stranger = await listen({ token: 'made-up' });
  const { order } = (await cafe.order(sara, [['Espresso']]).expect(201)).body;
  const tracking = await listen({ order: order.tracking_url.split('/').pop() });
  await nida.post(`/staff/orders/${order.id}/status`, { status: 'making' }).expect(200);
  await new Promise((r) => setTimeout(r, 100));
  assert.equal(bar.filter((c) => c === 'orders').length, 2);
  assert.equal(phone.filter((c) => c === 'orders').length, 2);
  assert.ok(tracking.includes('orders'));
  assert.ok(!stranger.includes('orders'));
  assert.ok(!otherBranch.includes('orders'));
});
