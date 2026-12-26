# ADR-003: Real-time updates

Push live order updates over WebSockets from the Node.js backend; the library is picked in Phase 2. Clients poll every five seconds while the socket is unavailable.
