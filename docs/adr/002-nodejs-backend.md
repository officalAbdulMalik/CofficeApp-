# ADR-002: Node.js backend

Status: accepted 2026-12-11 by the owner. Replaces the earlier Laravel 11 decision.

Use Node.js 22 with Express and MySQL for the API, owner panel, café website, queues, scheduler, and authentication. The website and owner panel are server-rendered with EJS templates so pages stay SEO-friendly and work without a front-end build step.

Trade-off: buyers of the white-label code need Node.js hosting rather than shared PHP hosting.
