import { WebSocketServer } from 'ws';
import { isStaffRole, userForToken } from './services/auth.js';

/**
 * Live updates (ADR-003). Messages only say what changed, e.g. `{"changed":"orders"}`;
 * clients fetch the data again through the API, so access rules live in one place.
 *
 * A client connects to /api/v1/realtime and sends one message:
 * `{"token": "…", "branch_id": 1}` for the app, `{"order": "<public token>"}` for
 * the tracking page, or `{}` for menu and wait times only.
 */
export function createRealtime() {
  const subscribers = new Map();

  function publish(topic, changed) {
    const message = JSON.stringify({ changed });
    for (const socket of subscribers.get(topic) ?? []) {
      if (socket.readyState === socket.OPEN) socket.send(message);
    }
  }

  function join(socket, topic) {
    if (!subscribers.has(topic)) subscribers.set(topic, new Set());
    subscribers.get(topic).add(socket);
    socket.topics.add(topic);
  }

  function leave(socket) {
    for (const topic of socket.topics) {
      subscribers.get(topic)?.delete(socket);
      if (subscribers.get(topic)?.size === 0) subscribers.delete(topic);
    }
    socket.topics.clear();
  }

  async function topicsFor(ctx, hello) {
    const topics = ['public'];
    if (/^[0-9a-f]{32}$/.test(hello.order ?? '')) topics.push(`order:${hello.order}`);
    const user = typeof hello.token === 'string' ? await userForToken(ctx, hello.token, 'api') : null;
    if (user) {
      topics.push(`user:${user.id}`);
      if (isStaffRole(user.role)) {
        const branchId = user.role === 'owner' ? Number(hello.branch_id) || user.branchId : user.branchId;
        if (branchId) topics.push(`branch:${branchId}`);
      }
    }
    return topics;
  }

  function attach(server, ctx) {
    const wss = new WebSocketServer({ server, path: '/api/v1/realtime', maxPayload: 2048 });
    wss.on('connection', (socket) => {
      socket.topics = new Set();
      socket.isAlive = true;
      socket.on('pong', () => { socket.isAlive = true; });
      socket.on('error', () => socket.terminate());
      socket.on('close', () => leave(socket));
      socket.on('message', async (data) => {
        try {
          const hello = JSON.parse(data.toString());
          const topics = await topicsFor(ctx, hello ?? {});
          leave(socket);
          for (const topic of topics) join(socket, topic);
          socket.send('{"changed":"connected"}');
        } catch {
          socket.close(1008, 'Bad message');
        }
      });
    });
    const heartbeat = setInterval(() => {
      for (const socket of wss.clients) {
        if (!socket.isAlive) {
          socket.terminate();
          continue;
        }
        socket.isAlive = false;
        socket.ping();
      }
    }, 30000);
    wss.on('close', () => clearInterval(heartbeat));
    return wss;
  }

  return { publish, attach };
}
