// First install of a real café: tables, the starting menu, one branch and the
// owner's account. Usage: npm run setup -- --email you@cafe.com --name "Your name" --branch "Main Street"
// The password is read from OWNER_PASSWORD, or typed when asked.

import { createInterface } from 'node:readline/promises';
import { parseArgs } from 'node:util';
import { hashSecret } from '../domain/crypto.js';
import { hoursSaddar, insertBase } from './base.js';
import { migrate } from './migrate.js';
import { createDb } from './pool.js';

export async function setupCafe(db, { email, name, branch, password, timezone = 'Asia/Karachi' }) {
  if (!/^\S+@\S+\.\S+$/.test(email ?? '')) throw new Error('Pass the owner’s email with --email');
  if (String(password ?? '').length < 8) throw new Error('The password needs at least 8 characters');
  if (await db.one("SELECT id FROM users WHERE role = 'owner' LIMIT 1")) throw new Error('This café is already set up. Sign in at /owner.');
  await db.tx(async (tx) => {
    const { insertId } = await tx.run('INSERT INTO branches (area, timezone, hours_json) VALUES (?, ?, ?)', [branch || 'Main branch', timezone, JSON.stringify(hoursSaddar)]);
    await insertBase(tx);
    await tx.run("INSERT INTO users (role, name, email, password_hash, branch_id, created_at) VALUES ('owner', ?, ?, ?, ?, UTC_TIMESTAMP())", [
      name || 'Owner', email.toLowerCase(), hashSecret(password), insertId,
    ]);
  });
}

if (import.meta.filename === process.argv[1]) {
  const { values } = parseArgs({ options: { email: { type: 'string' }, name: { type: 'string' }, branch: { type: 'string' }, timezone: { type: 'string' } } });
  const db = createDb();
  try {
    await migrate(db);
    let password = process.env.OWNER_PASSWORD;
    if (!password) {
      const rl = createInterface({ input: process.stdin, output: process.stdout });
      password = await rl.question('Choose an owner password (8+ characters): ');
      rl.close();
    }
    await setupCafe(db, { ...values, password });
    console.log('Ready. Run "npm start" and sign in at /owner.');
  } catch (error) {
    console.error(error.message);
    process.exitCode = 1;
  } finally {
    await db.close();
  }
}
