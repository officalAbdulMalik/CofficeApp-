import { redeemable, STAMP_GOAL } from '../domain/loyalty.js';
import { notify } from './notifications.js';

const REWARD_TITLE = { stamps: 'Free drink', birthday: 'Free birthday drink', promo: 'Free drink offer' };

export async function stampBalance(db, userId) {
  const row = await db.one('SELECT COALESCE(SUM(delta), 0) AS n FROM stamp_ledger WHERE user_id = ?', [userId]);
  return Number(row.n);
}

/** Adds (or takes back) stamps; every full card turns into a free-drink reward. */
export async function addStamps(ctx, db, userId, delta, reason, orderId = null) {
  if (delta === 0) return;
  const now = ctx.now();
  const insert = (d, r) =>
    db.run('INSERT INTO stamp_ledger (user_id, delta, reason, order_id, created_at) VALUES (?, ?, ?, ?, ?)', [userId, d, r, orderId, now]);
  // Serializes two orders finishing at once for the same customer.
  await db.one('SELECT id FROM users WHERE id = ? FOR UPDATE', [userId]);
  await insert(delta, reason);
  const { rewards } = redeemable(await stampBalance(db, userId));
  for (let i = 0; i < rewards; i++) {
    await insert(-STAMP_GOAL, 'reward_redeem');
    await grantReward(ctx, db, userId, 'stamps');
  }
}

export async function grantReward(ctx, db, userId, type, expiresAt = null) {
  await db.run('INSERT INTO rewards (user_id, type, created_at, expires_at) VALUES (?, ?, ?, ?)', [userId, type, ctx.now(), expiresAt]);
  await notify(ctx, db, userId, {
    type: 'reward',
    title: type === 'birthday' ? 'Happy birthday! A drink is on us' : 'You have a free drink',
    body: 'Use it at checkout on any drink, any size.',
  });
}

export async function availableRewards(ctx, db, userId) {
  const rows = await db.all(
    'SELECT * FROM rewards WHERE user_id = ? AND used_at IS NULL AND (expires_at IS NULL OR expires_at > ?) ORDER BY expires_at IS NULL, expires_at, id',
    [userId, ctx.now()],
  );
  return rows.map((r) => ({ id: r.id, type: r.type, title: REWARD_TITLE[r.type], detail: 'Any drink, any size', expiresAt: r.expires_at }));
}

export async function rewardsView(ctx, userId) {
  const user = await ctx.db.one('SELECT referral_code FROM users WHERE id = ?', [userId]);
  return {
    stamps: Math.max(0, await stampBalance(ctx.db, userId)),
    goal: STAMP_GOAL,
    rewards: await availableRewards(ctx, ctx.db, userId),
    referralCode: user?.referral_code ?? null,
  };
}
