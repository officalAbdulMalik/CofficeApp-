import { AppError, invalid, notFound } from '../errors.js';
import { STAMP_GOAL } from '../domain/loyalty.js';
import { normalizePhone } from './auth.js';
import { availableRewards, stampBalance } from './loyalty.js';

export function userView(u) {
  return {
    id: u.id,
    name: u.name,
    phone: u.phone,
    role: u.role,
    birthday: u.birthday,
    branch_id: u.branch_id,
    favourite_branch_id: u.favourite_branch_id,
    order_notifications: Boolean(u.order_notifications),
  };
}

const isDate = (d) => /^\d{4}-\d\d-\d\d$/.test(d) && !Number.isNaN(Date.parse(d)) && new Date(d).toISOString().slice(0, 10) === d;

export async function updateMe(ctx, user, input) {
  const set = {};
  if (input.name !== undefined) {
    set.name = String(input.name ?? '').trim().slice(0, 80);
    if (!set.name) throw invalid('Enter your name', { name: ['Required'] });
  }
  if (input.birthday !== undefined) {
    if (input.birthday !== null && (!isDate(String(input.birthday)) || input.birthday > ctx.now().toISOString().slice(0, 10))) {
      throw invalid('Enter a real birthday', { birthday: ['Not a date'] });
    }
    set.birthday = input.birthday;
  }
  if (input.order_notifications !== undefined) set.order_notifications = input.order_notifications ? 1 : 0;
  if (input.favourite_branch_id !== undefined) {
    const branch = await ctx.db.one('SELECT id FROM branches WHERE id = ? AND is_active = 1', [Number(input.favourite_branch_id) || 0]);
    if (!branch) throw invalid('Pick a branch', { favourite_branch_id: ['Unknown branch'] });
    set.favourite_branch_id = branch.id;
  }
  const code = String(input.referral_code ?? '').trim().toUpperCase();
  if (code) {
    const friend = await ctx.db.one("SELECT id FROM users WHERE referral_code = ? AND role = 'customer' AND deleted_at IS NULL", [code]);
    if (!friend || friend.id === user.id) throw invalid('That invite code isn’t right', { referral_code: ['Unknown code'] });
    // An invite only counts for people who haven't bought anything yet.
    const bought = await ctx.db.one("SELECT id FROM orders WHERE user_id = ? AND status = 'picked_up' LIMIT 1", [user.id]);
    if (!user.referred_by && !bought) set.referred_by = friend.id;
  }
  const columns = Object.keys(set);
  if (columns.length > 0) {
    await ctx.db.run(`UPDATE users SET ${columns.map((c) => `${c} = ?`).join(', ')} WHERE id = ?`, [...Object.values(set), user.id]);
  }
  return ctx.db.one('SELECT * FROM users WHERE id = ?', [user.id]);
}

/**
 * Deletes the account now: sign-ins, contact details and rewards go at once,
 * the name on old receipts is removed by the daily job within 30 days (§6.9).
 */
export async function deleteAccount(ctx, user) {
  await ctx.db.tx(async (db) => {
    const open = await db.one("SELECT id FROM orders WHERE user_id = ? AND status IN ('new','making','ready') LIMIT 1", [user.id]);
    if (open) throw new AppError(409, 'OPEN_ORDER', 'Pick up your open order first, then delete your account');
    await db.run('UPDATE users SET deleted_at = ?, phone = NULL, email = NULL, birthday = NULL, referral_code = NULL WHERE id = ?', [ctx.now(), user.id]);
    await db.run('DELETE FROM auth_tokens WHERE user_id = ?', [user.id]);
    if (user.phone) await db.run('DELETE FROM otp_codes WHERE phone = ?', [user.phone]);
    await db.run('DELETE FROM notifications WHERE user_id = ?', [user.id]);
    await db.run("UPDATE bean_subscriptions SET status = 'cancelled' WHERE user_id = ?", [user.id]);
  });
}

export async function reportProblem(ctx, user, { message, order_id: orderId }) {
  const text = String(message ?? '').trim().slice(0, 1000);
  if (!text) throw invalid('Tell us what went wrong', { message: ['Required'] });
  if (orderId) {
    const order = await ctx.db.one('SELECT id FROM orders WHERE id = ? AND user_id = ?', [Number(orderId) || 0, user.id]);
    if (!order) throw notFound('Order not found');
  }
  await ctx.db.run('INSERT INTO support_messages (user_id, order_id, message, created_at) VALUES (?, ?, ?, ?)', [user.id, orderId || null, text, ctx.now()]);
}

/** Counter loyalty lookup. Shows only a short name and masked number. */
export async function findMember(ctx, rawPhone) {
  const phone = normalizePhone(rawPhone, ctx.config.countryCode);
  const user = phone && (await ctx.db.one("SELECT * FROM users WHERE phone = ? AND role = 'customer' AND deleted_at IS NULL", [phone]));
  if (!user) return null;
  const [first, ...rest] = user.name.split(' ');
  return {
    id: user.id,
    name: rest.length ? `${first} ${rest.at(-1)[0]}.` : first || 'Member',
    masked_phone: `${phone.slice(0, 6)} •••• ${phone.slice(-3)}`,
    stamps: Math.max(0, await stampBalance(ctx.db, user.id)),
    goal: STAMP_GOAL,
    rewards: await availableRewards(ctx, ctx.db, user.id),
  };
}

// ---- Beans every two weeks (website) ----

export const SUBSCRIPTION_DAYS = 14;

export async function subscribeBeans(ctx, user, { item_id: itemId, branch_id: branchId }) {
  const item = await ctx.db.one("SELECT id FROM menu_items WHERE id = ? AND kind = 'beans' AND is_active = 1", [Number(itemId) || 0]);
  const branch = await ctx.db.one('SELECT id FROM branches WHERE id = ? AND is_active = 1', [Number(branchId) || 0]);
  if (!item || !branch) throw invalid('Pick a bag and a branch');
  const same = await ctx.db.one("SELECT id FROM bean_subscriptions WHERE user_id = ? AND item_id = ? AND status = 'active'", [user.id, item.id]);
  if (same) throw invalid('You already get this bag every two weeks');
  await ctx.db.run('INSERT INTO bean_subscriptions (user_id, item_id, branch_id, next_at, created_at) VALUES (?, ?, ?, ?, ?)', [
    user.id, item.id, branch.id, ctx.now(), ctx.now(),
  ]);
  await ctx.jobs.runBeanSubscriptions();
}

export async function listBeanSubscriptions(ctx, user) {
  return ctx.db.all(
    `SELECT s.id, s.next_at, i.name, b.area AS branch, i.price AS full_price FROM bean_subscriptions s
     JOIN menu_items i ON i.id = s.item_id JOIN branches b ON b.id = s.branch_id
     WHERE s.user_id = ? AND s.status = 'active' ORDER BY s.id`,
    [user.id],
  );
}

export async function cancelBeanSubscription(ctx, user, id) {
  const r = await ctx.db.run("UPDATE bean_subscriptions SET status = 'cancelled' WHERE id = ? AND user_id = ?", [Number(id) || 0, user.id]);
  if (r.affectedRows === 0) throw notFound('Subscription not found');
}

