// Scheduled work. Each job looks at the database for what is due, so a restart
// never loses or repeats anything.

import { addDays, dayBounds, zoned } from './domain/time.js';
import { BIRTHDAY_WINDOW_DAYS, nextBirthday } from './domain/loyalty.js';
import { grantReward } from './services/loyalty.js';
import { sendDueCampaigns } from './services/campaigns.js';
import { placeOrder } from './services/orders.js';
import { getBranch } from './services/branches.js';
import { SUBSCRIPTION_DAYS } from './services/customers.js';
import { AppError } from './errors.js';

export function createJobs(ctx) {
  /** Birthday drink: unlocked 7 days before, expires 7 days after (§6.7). */
  async function runBirthdays() {
    const today = zoned(ctx.now(), ctx.config.timezone).date;
    const people = await ctx.db.all(
      "SELECT id, birthday FROM users WHERE role = 'customer' AND deleted_at IS NULL AND birthday IS NOT NULL",
    );
    for (const p of people) {
      const date = nextBirthday(p.birthday, today);
      if (date > addDays(today, BIRTHDAY_WINDOW_DAYS)) continue;
      const since = new Date(ctx.now().getTime() - 300 * 86400000);
      await ctx.db.tx(async (db) => {
        await db.one('SELECT id FROM users WHERE id = ? FOR UPDATE', [p.id]);
        const had = await db.one("SELECT id FROM rewards WHERE user_id = ? AND type = 'birthday' AND created_at > ?", [p.id, since]);
        if (!had) await grantReward(ctx, db, p.id, 'birthday', dayBounds(addDays(date, BIRTHDAY_WINDOW_DAYS), ctx.config.timezone).to);
      });
    }
  }

  /** Removes names from deleted accounts and clears old sign-in data (§6.9). */
  async function runPrivacy() {
    const gone = await ctx.db.all("SELECT id FROM users WHERE role = 'customer' AND deleted_at IS NOT NULL AND purged_at IS NULL");
    for (const { id } of gone) {
      await ctx.db.run("UPDATE orders SET customer_name = 'Deleted customer' WHERE user_id = ?", [id]);
      await ctx.db.run("UPDATE support_messages SET message = '(removed)', status = 'done' WHERE user_id = ?", [id]);
      await ctx.db.run("UPDATE users SET name = '', purged_at = ? WHERE id = ?", [ctx.now(), id]);
    }
    const yesterday = new Date(ctx.now().getTime() - 86400000);
    await ctx.db.run('DELETE FROM otp_codes WHERE created_at < ?', [yesterday]);
    await ctx.db.run('DELETE FROM auth_failures WHERE created_at < ?', [yesterday]);
    await ctx.db.run('DELETE FROM auth_tokens WHERE expires_at < ?', [ctx.now()]);
  }

  /** Puts each due bag of beans on the branch queue once the branch is open. */
  async function runBeanSubscriptions() {
    const due = await ctx.db.all(
      `SELECT s.*, u.name AS customer_name FROM bean_subscriptions s JOIN users u ON u.id = s.user_id
       WHERE s.status = 'active' AND s.next_at <= ? AND u.deleted_at IS NULL`,
      [ctx.now()],
    );
    for (const s of due) {
      const branch = await getBranch(ctx, s.branch_id).catch(() => null);
      if (!branch?.isOpen || branch.orderingMode === 'off') continue;
      let days = SUBSCRIPTION_DAYS;
      try {
        await placeOrder(
          ctx, { userId: s.user_id },
          { branch_id: s.branch_id, channel: 'web', lines: [{ item_id: s.item_id, qty: 1 }] },
          `beans-${s.id}-${s.next_at.toISOString().slice(0, 10)}`,
          { discountBp: ctx.brand.beansDiscountBp, isAutomatic: true },
        );
      } catch (error) {
        if (!(error instanceof AppError)) throw error;
        days = 1; // sold out or closing: try again tomorrow
      }
      await ctx.db.run('UPDATE bean_subscriptions SET next_at = ? WHERE id = ?', [new Date(ctx.now().getTime() + days * 86400000), s.id]);
    }
  }

  const quietly = (name, job) => async () => {
    try {
      await job();
    } catch (error) {
      console.error(`Job ${name} failed:`, error);
    }
  };

  function start() {
    const minute = [quietly('campaigns', () => sendDueCampaigns(ctx)), quietly('beans', runBeanSubscriptions)];
    const hour = [quietly('birthdays', runBirthdays), quietly('privacy', runPrivacy)];
    const timers = [
      setInterval(async () => { for (const job of minute) await job(); }, 60000),
      setInterval(async () => { for (const job of hour) await job(); }, 3600000),
    ];
    for (const job of [...minute, ...hour]) job();
    return () => timers.forEach(clearInterval);
  }

  return { runBirthdays, runPrivacy, runBeanSubscriptions, start };
}
