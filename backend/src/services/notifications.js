/** Saves a message in the customer's in-app inbox and nudges their open app. */
export async function notify(ctx, db, userId, { type, title, body, orderId = null }) {
  await db.run('INSERT INTO notifications (user_id, type, title, body, order_id, created_at) VALUES (?, ?, ?, ?, ?, ?)', [
    userId, type, title, body, orderId, ctx.now(),
  ]);
  ctx.realtime.publish(`user:${userId}`, 'notifications');
}

export async function listNotifications(ctx, userId) {
  const rows = await ctx.db.all('SELECT * FROM notifications WHERE user_id = ? ORDER BY created_at DESC, id DESC LIMIT 50', [userId]);
  return rows.map((r) => ({
    id: r.id, type: r.type, title: r.title, body: r.body, order_id: r.order_id, created_at: r.created_at, is_read: r.read_at !== null,
  }));
}

export async function markRead(ctx, userId) {
  await ctx.db.run('UPDATE notifications SET read_at = ? WHERE user_id = ? AND read_at IS NULL', [ctx.now(), userId]);
}
