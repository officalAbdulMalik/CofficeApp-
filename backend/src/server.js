import { createServer } from 'node:http';
import { createApp } from './app.js';
import { createContext } from './context.js';
import { migrate } from './db/migrate.js';
import { createDb } from './db/pool.js';

const port = Number(process.env.PORT ?? 3000);
const db = createDb();

try {
  await migrate(db);
} catch (error) {
  console.error(`Can’t use the database: ${error.message}\nCheck DATABASE_URL and that MySQL is running (see backend/README.md).`);
  process.exit(1);
}
const ctx = await createContext({ db });
if (!(await db.one("SELECT id FROM users WHERE role = 'owner' LIMIT 1"))) {
  console.warn('No owner account yet. Run "npm run setup" for your café, or "npm run seed" for demo data.');
}

const server = createServer(createApp(ctx));
const sockets = ctx.realtime.attach(server, ctx);
const stopJobs = ctx.jobs.start();
server.listen(port, () => console.log(`${ctx.brand.name}: website on http://localhost:${port}, owner panel on /owner, API on /api/v1`));

for (const signal of ['SIGINT', 'SIGTERM']) {
  process.once(signal, () => {
    stopJobs();
    for (const client of sockets.clients) client.terminate();
    sockets.close();
    server.close(async () => {
      await db.close();
      process.exit(0);
    });
  });
}
