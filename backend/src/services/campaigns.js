import { invalid, notFound } from '../errors.js';
import { addDays, dayBounds, toInstant, zoned } from '../domain/time.js';
import { nextBirthday } from '../domain/loyalty.js';
import { addStamps, grantReward } from './loyalty.js';
import { notify } from './notifications.js';

export const SEGMENTS = [
  { id: 'regulars', name: 'Regulars', rule: '4+ orders in 30 days' },
  { id: 'slipping', name: 'Slipping away', rule: 'No order in 21+ days' },
  { id: 'new', name: 'New this month', rule: 'First order this month' },
  { id: 'birthdays', name: 'Birthdays', rule: 'Birthday in the next 7 days' },
  { id: 'all', name: 'All customers', rule: 'Everyone with an account' },
];

export const CHANNELS = [
  { id: 'push', name: 'App inbox' },
  { id: 'whatsapp', name: 'WhatsApp' },
  { id: 'sms', name: 'SMS' },
];

export const OFFERS = [
  { id: 'none', name: 'No offer' },
  { id: 'stamps_2', name: '2 bonus stamps' },
  { id: 'free_drink', name: 'Free drink' },
];

const ACTIVE = "u.role = 'customer' AND u.deleted_at IS NULL AND u.name <> ''";
const daysAgo = (now, days) => new Date(now.getTime() - days * 86400000);

/** Ids of the customers in a segment right now. */
export async function segmentUserIds(ctx, segment) {
  const now = ctx.now();
  const ids = (rows) => rows.map((r) => r.id);
  const spend = `FROM users u JOIN orders o ON o.user_id = u.id AND o.status <> 'cancelled' WHERE ${ACTIVE} GROUP BY u.id`;
  switch (segment) {
    case 'regulars':
      return ids(await ctx.db.all(`SELECT u.id ${spend} HAVING SUM(o.created_at >= ?) >= 4`, [daysAgo(now, 30)]));
    case 'slipping':
      return ids(await ctx.db.all(`SELECT u.id ${spend} HAVING MAX(o.created_at) < ?`, [daysAgo(now, 21)]));
    case 'new': {
      const today = zoned(now, ctx.config.timezone).date;
      return ids(await ctx.db.all(`SELECT u.id ${spend} HAVING MIN(o.created_at) >= ?`, [dayBounds(`${today.slice(0, 7)}-01`, ctx.config.timezone).from]));
    }
    case 'birthdays': {
      const today = zoned(now, ctx.config.timezone).date;
      const rows = await ctx.db.all(`SELECT u.id, u.birthday FROM users u WHERE ${ACTIVE} AND u.birthday IS NOT NULL`);
      return ids(rows.filter((r) => nextBirthday(r.birthday, today) <= addDays(today, 7)));
    }
    case 'all':
      return ids(await ctx.db.all(`SELECT u.id FROM users u WHERE ${ACTIVE}`));
    default:
      throw invalid('Pick who to send to');
  }
}

export async function customersView(ctx) {
  const segments = await Promise.all(SEGMENTS.map(async (s) => ({ ...s, count: (await segmentUserIds(ctx, s.id)).length })));
  const campaigns = await ctx.db.all('SELECT * FROM campaigns ORDER BY send_at DESC, id DESC LIMIT 20');
  for (const c of campaigns) {
    c.segmentName = SEGMENTS.find((s) => s.id === c.segment)?.name ?? c.segment;
    c.channelName = CHANNELS.find((x) => x.id === c.channel)?.name ?? c.channel;
    c.offerName = OFFERS.find((x) => x.id === c.offer)?.name;
    const result = await ctx.db.one(
      `SELECT COUNT(DISTINCT o.user_id) AS people, COALESCE(SUM(o.total), 0) AS revenue FROM campaign_recipients r
       JOIN orders o ON o.user_id = r.user_id AND o.status <> 'cancelled' AND o.created_at >= ? AND o.created_at < ? WHERE r.campaign_id = ?`,
      [c.send_at, new Date(c.send_at.getTime() + 7 * 86400000), c.id],
    );
    c.ordered = result.people;
    c.revenue = Number(result.revenue);
  }
  const messages = await ctx.db.all(
    `SELECT m.*, u.name, u.phone, o.code FROM support_messages m JOIN users u ON u.id = m.user_id LEFT JOIN orders o ON o.id = m.order_id
     ORDER BY m.status = 'done', m.created_at DESC LIMIT 20`,
  );
  return { segments, campaigns, messages, channels: CHANNELS.map((c) => ({ ...c, isReady: c.id === 'push' || ctx.messenger.supports(c.id) })), offers: OFFERS };
}

export async function createCampaign(ctx, user, input) {
  const message = String(input.message ?? '').trim();
  if (!message) throw invalid('Write a message before sending');
  if (message.length > 300) throw invalid('Keep the message under 300 characters');
  if (!SEGMENTS.some((s) => s.id === input.segment)) throw invalid('Pick who to send to');
  if (!CHANNELS.some((c) => c.id === input.channel)) throw invalid('Pick a channel');
  if (input.channel !== 'push' && !ctx.messenger.supports(input.channel)) throw invalid('That channel isn’t set up yet');
  if (!OFFERS.some((o) => o.id === (input.offer || 'none'))) throw invalid('Pick an offer');
  const today = zoned(ctx.now(), ctx.config.timezone).date;
  const expiry = input.expiry || null;
  if (expiry && (!/^\d{4}-\d\d-\d\d$/.test(expiry) || expiry < today)) throw invalid('The offer has to expire today or later');
  let sendAt = ctx.now();
  if (input.sendAt) {
    if (!/^\d{4}-\d\d-\d\dT\d\d:\d\d$/.test(input.sendAt)) throw invalid('Pick a send time');
    sendAt = toInstant(input.sendAt.slice(0, 10), input.sendAt.slice(11), ctx.config.timezone);
    if (sendAt < new Date(ctx.now().getTime() - 60000)) throw invalid('That send time has already passed');
    if (expiry && expiry < input.sendAt.slice(0, 10)) throw invalid('The offer would expire before it is sent');
  }
  const { insertId } = await ctx.db.run(
    'INSERT INTO campaigns (segment, channel, message, offer, offer_expires, send_at, created_by, created_at) VALUES (?, ?, ?, ?, ?, ?, ?, ?)',
    [input.segment, input.channel, message, input.offer || 'none', expiry, sendAt, user.id, ctx.now()],
  );
  await sendDueCampaigns(ctx);
  return ctx.db.one('SELECT * FROM campaigns WHERE id = ?', [insertId]);
}

export async function cancelCampaign(ctx, id) {
  const r = await ctx.db.run("UPDATE campaigns SET status = 'cancelled' WHERE id = ? AND status = 'scheduled'", [id]);
  if (r.affectedRows === 0) throw notFound('That campaign was already sent or cancelled');
}

/** Sends every campaign whose time has come. Each is claimed first, so it never goes out twice. */
export async function sendDueCampaigns(ctx) {
  for (const c of await ctx.db.all("SELECT * FROM campaigns WHERE status = 'scheduled' AND send_at <= ?", [ctx.now()])) {
    const claimed = await ctx.db.run("UPDATE campaigns SET status = 'sending' WHERE id = ? AND status = 'scheduled'", [c.id]);
    if (claimed.affectedRows === 0) continue;
    let sent = 0;
    let failed = 0;
    for (const userId of await segmentUserIds(ctx, c.segment)) {
      try {
        const user = await ctx.db.one('SELECT id, phone FROM users WHERE id = ?', [userId]);
        if (c.channel !== 'push') await ctx.messenger.send(c.channel, user.phone, c.message);
        await ctx.db.tx(async (db) => {
          await db.run('INSERT INTO campaign_recipients (campaign_id, user_id) VALUES (?, ?)', [c.id, userId]);
          await notify(ctx, db, userId, { type: 'campaign', title: ctx.brand.name, body: c.message });
          if (c.offer === 'stamps_2') await addStamps(ctx, db, userId, 2, 'promo');
          if (c.offer === 'free_drink') {
            await grantReward(ctx, db, userId, 'promo', c.offer_expires ? dayBounds(c.offer_expires, ctx.config.timezone).to : null);
          }
        });
        sent += 1;
      } catch (error) {
        failed += 1;
        console.error(`Campaign ${c.id}: one message failed (${error.message})`);
      }
    }
    await ctx.db.run("UPDATE campaigns SET status = 'sent', sent_count = ?, failed_count = ? WHERE id = ?", [sent, failed, c.id]);
  }
}
