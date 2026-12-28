# ADR-003: Real-time updates

Push live order updates over WebSockets from the Node.js backend with the [`ws`](https://github.com/websockets/ws) library. The socket at `/api/v1/realtime` only says what changed (orders, menu, branches, notifications or shifts); clients then fetch it through the API, so there is one source of truth and one permission check. Clients poll every five seconds while the socket is unavailable.
