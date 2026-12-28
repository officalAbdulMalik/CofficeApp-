import { readdirSync, readFileSync } from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { createDb } from './pool.js';

const folder = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '../../migrations');

/** Runs every migration file not applied yet, in name order. Safe to call on each start. */
export async function migrate(db) {
  await db.run('CREATE TABLE IF NOT EXISTS migrations (name VARCHAR(120) PRIMARY KEY, applied_at DATETIME NOT NULL)');
  const applied = new Set((await db.all('SELECT name FROM migrations')).map((r) => r.name));
  const ran = [];
  for (const file of readdirSync(folder).filter((f) => f.endsWith('.sql')).sort()) {
    if (applied.has(file)) continue;
    const sql = readFileSync(path.join(folder, file), 'utf8').replace(/^--.*$/gm, '');
    for (const statement of sql.split(/;\s*\n/).map((s) => s.trim()).filter(Boolean)) {
      await db.run(statement);
    }
    await db.run('INSERT INTO migrations (name, applied_at) VALUES (?, UTC_TIMESTAMP())', [file]);
    ran.push(file);
  }
  return ran;
}

// npm run migrate: for deploys that update tables before starting the new version.
if (import.meta.filename === process.argv[1]) {
  const db = createDb();
  try {
    const ran = await migrate(db);
    console.log(ran.length ? `Applied ${ran.join(', ')}` : 'Already up to date.');
  } catch (error) {
    console.error(error.message);
    process.exitCode = 1;
  } finally {
    await db.close();
  }
}
